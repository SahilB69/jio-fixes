#!/system/bin/sh
# customize.sh — Runs during Magisk module installation
# 1. Installs matching pre-patched system binaries for 23.1.11 / 24.1.39 / 25.1.9 if present,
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
  *24.1.39*) FW="24.1.39" ;;
  *25.1.9*)  FW="25.1.9" ;;
esac

if [ -n "$FW" ] && [ -d "$MODPATH/fw_patches/$FW" ]; then
  ui_print "- Installing patched binaries for $FW..."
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
  ui_print "- (Optional) Patch your own services.jar/PackageInstaller/DroidTvSettings per docs/smali_patches.md."
  rm -rf "$MODPATH/system/priv-app/PackageInstaller" \
         "$MODPATH/system/system_ext/priv-app/DroidTvSettings"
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
  elif "$GREP_BIN" -q 'u:r:priv_app:' "$WV_SRC" 2>/dev/null; then
    mkdir -p "$(dirname "$WV_DST")"
    cp -f "$WV_SRC" "$WV_DST" && \
      ui_print "- Preserved existing patched libwvhidl.so for Cast signRSA."
  else
    ui_print "- libwvhidl.so does not need Cast signRSA patch; skipping."
  fi
fi

# Auto-fix MGM (MindTheGapps) module if installed
for MGM_DIR in /data/adb/modules/MGM /data/adb/modules_update/MGM; do
  [ -d "$MGM_DIR/system" ] || continue
  ui_print "- Found MGM module at $MGM_DIR; applying Jio STB GApps fixes..."

  # Move GoogleServicesFramework from system_ext/priv-app to product/priv-app
  GSF_SRC="$MGM_DIR/system/system_ext/priv-app/GoogleServicesFramework/GoogleServicesFramework.apk"
  GSF_DST_DIR="$MGM_DIR/system/product/priv-app/GoogleServicesFramework"
  if [ -f "$GSF_SRC" ] && [ ! -f "$GSF_DST_DIR/GoogleServicesFramework.apk" ]; then
    mkdir -p "$GSF_DST_DIR"
    mv "$GSF_SRC" "$GSF_DST_DIR/GoogleServicesFramework.apk"
    rmdir "$MGM_DIR/system/system_ext/priv-app/GoogleServicesFramework" 2>/dev/null || true
    ui_print "  + Moved GoogleServicesFramework to /product/priv-app"
  fi

  # Merge GSF privapp-permissions into product XML
  SE_XML="$MGM_DIR/system/system_ext/etc/permissions/privapp-permissions-google-se.xml"
  P_XML="$MGM_DIR/system/product/etc/permissions/privapp-permissions-google-p.xml"
  if [ -f "$SE_XML" ] && [ -f "$P_XML" ] && ! grep -q 'package="com.google.android.gsf"' "$P_XML"; then
    GSF_BLOCK=$(sed -n '/<privapp-permissions package="com.google.android.gsf">/,/<\/privapp-permissions>/p' "$SE_XML")
    if [ -n "$GSF_BLOCK" ]; then
      awk -v block="$GSF_BLOCK" '/<\/permissions>/ { print block } { print }' "$P_XML" > "${P_XML}.tmp" && \
        mv "${P_XML}.tmp" "$P_XML"
      chmod 644 "$P_XML"
      ui_print "  + Merged GSF privapp-permissions into product XML"
    fi
  fi

  # Extract 32-bit armeabi-v7a .so libs into lib/arm/ for GmsCore, Cast, Katniss, Play Store
  if command -v unzip >/dev/null 2>&1; then
    for APP in PrebuiltGmsCorePano AndroidMediaShell Katniss Tubesky; do
      APP_DIR="$MGM_DIR/system/product/priv-app/$APP"
      APK="$APP_DIR/$APP.apk"
      if [ -f "$APK" ] && [ -z "$(ls -A "$APP_DIR/lib/arm" 2>/dev/null)" ]; then
        mkdir -p "$APP_DIR/lib/arm"
        unzip -oq -j "$APK" "lib/armeabi-v7a/*.so" -d "$APP_DIR/lib/arm/" 2>/dev/null || true
        chmod 755 "$APP_DIR/lib" "$APP_DIR/lib/arm" 2>/dev/null || true
        chmod 644 "$APP_DIR/lib/arm/"*.so 2>/dev/null || true
        ui_print "  + Extracted 32-bit lib/arm/*.so for $APP"
      fi
    done
  fi
done

# Clear package cache so Android re-scans patched system APKs
ui_print "- Clearing package_cache..."
rm -rf /data/system/package_cache/*

set_perm_recursive "$MODPATH" 0 0 0755 0644
[ -f "$WV_DST" ] && chcon u:object_r:vendor_file:s0 "$WV_DST" 2>/dev/null || true
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
