#!/system/bin/sh
# customize.sh — Runs during Magisk module installation
# 1. Installs matching pre-patched system binaries for 23.1.11 if present,
#    or falls back cleanly to universal fixes on other firmwares without aborting.
# 2. Auto-fixes an installed MGM (MindTheGapps) Magisk module if present:
#    - Moves GoogleServicesFramework to /product/priv-app/ + merges privapp-permissions
#    - Extracts 32-bit lib/armeabi-v7a/*.so into lib/arm/ for GmsCore, Cast, Katniss, Play Store

BUILD_ID=$(getprop ro.build.display.id)
DEV_MODEL=$(getprop ro.product.model)
ui_print "- Detected model: ${DEV_MODEL:-unknown}"
ui_print "- Detected firmware: $BUILD_ID"

FW=""
case "$BUILD_ID" in
  *23.1.11*) FW="23.1.11" ;;
esac

if [ -n "$FW" ] && [ -d "$MODPATH/fw_patches/$FW" ]; then
  ui_print "- Installing patched binaries for $FW..."
  if [ -f "$MODPATH/fw_patches/$FW/SHA256SUMS" ] && command -v sha256sum >/dev/null 2>&1; then
    (cd "$MODPATH/fw_patches/$FW" && sha256sum -c SHA256SUMS >/dev/null 2>&1) || \
      abort "! Checksum mismatch in fw_patches/$FW; aborting install."
  fi
  mkdir -p "$MODPATH/system/framework" \
           "$MODPATH/system/priv-app/PackageInstaller" \
           "$MODPATH/system/system_ext/priv-app/DroidTvSettings"

  cp -f "$MODPATH/fw_patches/$FW/services.jar" \
        "$MODPATH/system/framework/services.jar" || abort "! Failed to copy services.jar"
  cp -f "$MODPATH/fw_patches/$FW/PackageInstaller.apk" \
        "$MODPATH/system/priv-app/PackageInstaller/PackageInstaller.apk" || abort "! Failed to copy PackageInstaller.apk"
  cp -f "$MODPATH/fw_patches/$FW/DroidTvSettings.apk" \
        "$MODPATH/system/system_ext/priv-app/DroidTvSettings/DroidTvSettings.apk" || abort "! Failed to copy DroidTvSettings.apk"
else
  ui_print "- No pre-patched system binaries for $BUILD_ID; installing universal fixes only."
  # Remove the placeholder PackageInstaller/DroidTvSettings dirs (including their .replace
  # markers) and the debug-signed mac_permissions override so stock system APKs remain active.
  rm -rf "$MODPATH/system/priv-app/PackageInstaller" \
         "$MODPATH/system/system_ext/priv-app/DroidTvSettings" \
         "$MODPATH/system/system_ext/etc/selinux/system_ext_mac_permissions.xml"
  rmdir "$MODPATH/system/system_ext/etc/selinux" \
        "$MODPATH/system/system_ext/etc" \
        "$MODPATH/system/system_ext" 2>/dev/null || true
fi

# Remove unused firmware binaries so zero extra files remain
rm -rf "$MODPATH/fw_patches"

# Systemlessly patch /vendor/lib/libwvhidl.so so mediashell (running in u:r:priv_app:)
# passes Widevine signRSA caller check required for Cast JWT auth & screen casting.
WV_REL="vendor/lib/libwvhidl.so"
WV_DST="$MODPATH/system/$WV_REL"
MP=$(magisk --path 2>/dev/null || true)
if [ -n "$MP" ] && [ -f "$MP/.magisk/mirror/$WV_REL" ]; then
  WV_SRC="$MP/.magisk/mirror/$WV_REL"
else
  WV_SRC="/$WV_REL"
fi

if [ -f "$WV_SRC" ]; then
  GREP_BIN="/system/bin/grep"
  [ -x "$GREP_BIN" ] || GREP_BIN="grep"
  WV_OFFS=$("$GREP_BIN" -boa 'mediashell_app' "$WV_SRC" 2>/dev/null | cut -d: -f1)
  if [ -n "$WV_OFFS" ]; then
    mkdir -p "$(dirname "$WV_DST")"
    if cp -f "$WV_SRC" "$WV_DST"; then
      WV_PATCHED=0
      for OFF in $WV_OFFS; do
        CUR=$(dd if="$WV_DST" bs=1 skip="$OFF" count=15 2>/dev/null | tr '\0' '@')
        if [ "$CUR" = "mediashell_app@" ]; then
          printf 'u:r:priv_app:\000\000' | dd of="$WV_DST" bs=1 seek="$OFF" conv=notrunc 2>/dev/null
          NEW=$(dd if="$WV_DST" bs=1 skip="$OFF" count=15 2>/dev/null | tr '\0' '@')
          if [ "$NEW" = "u:r:priv_app:@@" ]; then
            WV_PATCHED=$((WV_PATCHED + 1))
          fi
        fi
      done
      if [ "$WV_PATCHED" -gt 0 ]; then
        ui_print "- Patched libwvhidl.so for Cast signRSA / screen casting ($WV_PATCHED match)."
      else
        ui_print "- Warning: Failed to verify libwvhidl.so patch; skipping."
        rm -f "$WV_DST"
      fi
    else
      ui_print "- Warning: Failed to copy $WV_SRC; skipping Cast patch."
    fi
  elif [ -f "/data/adb/modules/jio-fixes/system/$WV_REL" ] && \
       "$GREP_BIN" -q 'u:r:priv_app:' "/data/adb/modules/jio-fixes/system/$WV_REL" 2>/dev/null; then
    # On newer Magisk without .magisk/mirror/, upgrades see the already-mounted patched overlay.
    mkdir -p "$(dirname "$WV_DST")"
    cp -f "/data/adb/modules/jio-fixes/system/$WV_REL" "$WV_DST" && \
      ui_print "- Preserved existing patched libwvhidl.so for Cast signRSA."
  else
    ui_print "- libwvhidl.so does not need Cast signRSA patch; skipping."
  fi
fi

# Systemlessly patch /vendor/lib/hw/audio.primary.amlogic.so (23.1.11) to fix an
# ABBA deadlock between a2dp_out_close (holds a2dp_lock across pthread_join) and
# a2dp_out_monitor_thread (blocked on pthread_mutex_lock(a2dp_lock)). Replace the
# monitor thread's lock with pthread_mutex_trylock so it exits cleanly on close
# instead of wedging audio.service-droidlogic / amlAudioMixer16 until HAL restart.
AUD_REL="vendor/lib/hw/audio.primary.amlogic.so"
AUD_DST="$MODPATH/system/$AUD_REL"
AUD_ORIG_SHA="e184fbfb265720b944cb534ef8b6bc0eee1efa73f857e94af1137d0494732a41"
AUD_PATCHED_SHA="6ee57af67d9bc8e0eaed52ad04ea8516432b3e1e3245688350888a61f70ab875"
if [ -n "$MP" ] && [ -f "$MP/.magisk/mirror/$AUD_REL" ]; then
  AUD_SRC="$MP/.magisk/mirror/$AUD_REL"
else
  AUD_SRC="/$AUD_REL"
fi

if [ -f "$AUD_SRC" ] && command -v sha256sum >/dev/null 2>&1; then
  AUD_SHA=$(sha256sum "$AUD_SRC" 2>/dev/null | cut -d' ' -f1)
  if [ "$AUD_SHA" = "$AUD_ORIG_SHA" ]; then
    mkdir -p "$(dirname "$AUD_DST")"
    if cp -f "$AUD_SRC" "$AUD_DST"; then
      printf '\050\106\110\360\026\351\000\050\012\321\100\362\154\060\300\362\001\000\132\370\000\000\150\261\120\106\001\360\023\371\011\340\000\044\013\340\000\277\000\277\000\277\000\277\000\277\000\277\000\277\000\277' | \
        dd of="$AUD_DST" bs=1 seek=272384 conv=notrunc 2>/dev/null
      NEW_SHA=$(sha256sum "$AUD_DST" 2>/dev/null | cut -d' ' -f1)
      if [ "$NEW_SHA" = "$AUD_PATCHED_SHA" ]; then
        ui_print "- Patched audio.primary.amlogic.so for A2DP disconnect deadlock."
      else
        ui_print "- Warning: Failed to verify audio.primary.amlogic.so patch; skipping."
        rm -f "$AUD_DST"
      fi
    else
      ui_print "- Warning: Failed to copy $AUD_SRC; skipping A2DP deadlock patch."
    fi
  elif [ "$AUD_SHA" = "$AUD_PATCHED_SHA" ]; then
    mkdir -p "$(dirname "$AUD_DST")"
    cp -f "$AUD_SRC" "$AUD_DST" && \
      ui_print "- Preserved existing patched audio.primary.amlogic.so for A2DP deadlock fix."
  elif [ -f "/data/adb/modules/jio-fixes/system/$AUD_REL" ] && \
       [ "$(sha256sum "/data/adb/modules/jio-fixes/system/$AUD_REL" 2>/dev/null | cut -d' ' -f1)" = "$AUD_PATCHED_SHA" ]; then
    mkdir -p "$(dirname "$AUD_DST")"
    cp -f "/data/adb/modules/jio-fixes/system/$AUD_REL" "$AUD_DST" && \
      ui_print "- Preserved existing patched audio.primary.amlogic.so for A2DP deadlock fix."
  else
    ui_print "- audio.primary.amlogic.so does not match known 23.1.11 build; skipping A2DP deadlock patch."
  fi
fi

# Auto-fix MGM (MindTheGapps) module if installed
. "$MODPATH/fix_mgm.sh"

# Remove prior /data/app user-app installs for bundled /system/app packages so Android
# mounts them cleanly as system apps on reboot without signature or shadowing conflicts
if [ "${BOOTMODE:-false}" = "true" ] && command -v pm >/dev/null 2>&1; then
  for PKG in com.google.android.youtube.tv com.sahil.btshortcut; do
    PKG_PATH=$(pm path "$PKG" 2>/dev/null | head -n 1 | tr -d '\r')
    case "$PKG_PATH" in
      package:/data/app/*)
        if ! dumpsys package "$PKG" 2>/dev/null | grep -q 'UPDATED_SYSTEM_APP'; then
          if [ "$PKG" = "com.google.android.youtube.tv" ]; then
            ui_print "! Warning: Removing user-installed $PKG (and its data) so YouTubeTVBridge takes over."
          else
            ui_print "- Removing user-installed $PKG so system app takes over..."
          fi
          am force-stop "$PKG" 2>/dev/null || true
          pm uninstall "$PKG" >/dev/null 2>&1 || true
        fi
        ;;
    esac
  done
fi

# Clear package cache, dalvik cache for patched/bundled APKs & framework, and overlay idmaps so Android re-scans them
ui_print "- Clearing package_cache & overlay idmaps..."
rm -rf /data/system/package_cache/*
rm -f /data/dalvik-cache/*/*services.jar* \
      /data/dalvik-cache/*/*JioBtAudioHelper* \
      /data/dalvik-cache/*/*YouTubeTVBridge* \
      /data/dalvik-cache/*/*BluetoothToggle* \
      /data/dalvik-cache/*/*PackageInstaller* \
      /data/dalvik-cache/*/*DroidTvSettings*
rm -f /data/resource-cache/*DoubleTapHomeOverlay* /data/resource-cache/*TvSettingsOverlay*

set_perm_recursive "$MODPATH" 0 0 0755 0644
[ -f "$WV_DST" ] && chcon u:object_r:vendor_file:s0 "$WV_DST" 2>/dev/null || true
[ -f "$AUD_DST" ] && chcon u:object_r:vendor_file:s0 "$AUD_DST" 2>/dev/null || true
MAC_XML="$MODPATH/system/system_ext/etc/selinux/system_ext_mac_permissions.xml"
[ -f "$MAC_XML" ] && chcon u:object_r:mac_perms_file:s0 "$MAC_XML" 2>/dev/null || true
set_perm "$MODPATH/fix_mgm.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
