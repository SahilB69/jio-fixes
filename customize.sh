#!/system/bin/sh
# customize.sh — runs during `magisk --install-module`.
#
# Behaviour:
#   1. Identifies the device from model + build id + sdk + abi. Unknown devices abort
#      before anything is written; there is no "universal" fallback that modifies a
#      box we have not validated.
#   2. Resolves the feature plan (profile defaults <- /data/adb/jio-fixes/config.conf).
#   3. Stages only the payload the plan selects, and only where no other module owns
#      the same path. Conflicts are skipped and reported instead of being overwritten.
#   4. Records the resolved plan in plan.conf, which the boot scripts obey verbatim.
#
# Nothing here uninstalls a package, disables a package, or rewrites user data.

MODROOT="$MODPATH"
[ -n "$MODROOT" ] || { echo "! MODPATH missing"; exit 1; }

. "$MODROOT/lib/common.sh"
JF_MODPATH="$MODROOT"
JF_PROFILE_DIR="$MODROOT/profiles"
JF_PAYLOAD="$MODROOT/payload"
. "$MODROOT/lib/profile.sh"

PLANFILE="$MODROOT/plan.conf"
CONFLICTS="$MODROOT/conflicts.txt"
: > "$CONFLICTS"

jf_note "jio-fixes installer"
jf_identity_lines > "$MODROOT/.identity"
while IFS= read -r _l; do jf_note "  $_l"; done < "$MODROOT/.identity"

PROFILE=$(jf_match_profile)
if [ -z "$PROFILE" ]; then
  jf_note "No changes were made. Supported targets are listed in docs/compatibility.md."
  jf_note "If this is a Jio STB, run tools/preview.sh and report the identity above."
  jf_die "unsupported device: $(jf_unsupported_reason)"
fi
jf_note "profile: $(jf_conf_get "$PROFILE" id)"
PLAN=$(jf_resolve "$PROFILE")

jf_plan_get_plan() {
  printf '%s\n' "$PLAN" | awk -F= -v k="$1" '$1==k {print substr($0, length(k)+2); exit}'
}

FW=$(jf_plan_get_plan fw)
INSTALL_FW=$(jf_plan_get_plan install_fw)
P_HOME=$(jf_plan_get_plan home)
P_YOUTUBE=$(jf_plan_get_plan youtube)
P_DEBLOAT=$(jf_plan_get_plan debloat)
P_DEBLOAT_CUSTOM=$(jf_plan_get_plan debloat_custom)
P_TELEMETRY=$(jf_plan_get_plan telemetry_block)
P_BOOTART=$(jf_plan_get_plan boot_art)
P_BOOTVIDEO=$(jf_plan_get_plan boot_video_mute)
P_CHIME=$(jf_plan_get_plan wake_chime)
P_KEYLAYOUT=$(jf_plan_get_plan keylayout)
P_CPU=$(jf_plan_get_plan cpu)
P_ZRAM=$(jf_plan_get_plan zram)
P_ANIM=$(jf_plan_get_plan animations)
P_CEC=$(jf_plan_get_plan cec)
P_INACTIVITY=$(jf_plan_get_plan inactivity)
P_ASSISTANT=$(jf_plan_get_plan assistant)
P_PROVISION=$(jf_plan_get_plan provisioning)
P_ADB=$(jf_plan_get_plan adb_keepalive)
P_GOOGLE=$(jf_plan_get_plan google_fix)
P_BTAUDIO=$(jf_plan_get_plan bt_audio)
P_BTTOGGLE=$(jf_plan_get_plan bt_toggle)

jf_note "plan:"
for _k in home youtube debloat telemetry_block boot_art keylayout cpu zram animations cec inactivity assistant provisioning adb_keepalive google_fix bt_audio bt_toggle; do
  jf_note "  $_k=$(jf_plan_get_plan "$_k")"
done

# --- conflict detection ----------------------------------------------------
jf_conflict() {  # $1 = path relative to a module root
  for _d in /data/adb/modules/* /data/adb/modules_update/*; do
    [ -d "$_d" ] || continue
    case "$_d" in
      */jio-fixes) continue ;;
      */jio-fixes/*) continue ;;
    esac
    if [ -e "$_d/$1" ]; then
      printf '%s\n' "$(basename "$_d"):$1" | tee -a "$CONFLICTS" >/dev/null
      jf_warn "skipping $1: already provided by module '$(basename "$_d")'"
      return 0
    fi
  done
  return 1
}

stage_file() {  # $1 src (payload-relative), $2 dest (module-relative)
  [ -f "$JF_PAYLOAD/$1" ] || { jf_warn "payload missing: $1"; return 1; }
  jf_conflict "$2" && return 1
  mkdir -p "$MODROOT/$(dirname "$2")" || return 1
  cp -f "$JF_PAYLOAD/$1" "$MODROOT/$2" || { jf_warn "copy failed: $2"; return 1; }
  return 0
}

stage_tree() {  # $1 src dir (payload-relative), $2 dest prefix (module-relative)
  [ -d "$JF_PAYLOAD/$1" ] || return 0
  ( cd "$JF_PAYLOAD/$1" && find . -type f | sed 's|^\./||' ) | while IFS= read -r _f; do
    stage_file "$1/$_f" "$2/$_f"
  done
}

# --- firmware payload (all-or-nothing) ------------------------------------
if [ "$INSTALL_FW" = "1" ] && [ -n "$FW" ]; then
  FWDIR="$JF_PAYLOAD/fw/$FW"
  MANIFEST="$FWDIR/MANIFEST.sha256"
  if [ ! -d "$FWDIR" ]; then
    jf_die "profile '$FW' declares firmware payload but $FWDIR is missing"
  fi
  SHA=""
  if command -v sha256sum >/dev/null 2>&1; then SHA="sha256sum"
  elif [ -x /data/adb/magisk/busybox ]; then SHA="/data/adb/magisk/busybox sha256sum"; fi
  if [ -f "$MANIFEST" ] && [ -n "$SHA" ]; then
    if ! ( cd "$FWDIR" && $SHA -c MANIFEST.sha256 >/dev/null 2>&1 ); then
      jf_die "firmware payload failed integrity check; refusing to install partial binaries"
    fi
    jf_note "firmware payload integrity: OK ($FW)"
  else
    jf_warn "no checksum tool or manifest; installing firmware payload unverified"
  fi
  _skip=0
  for _rel in system/framework/services.jar \
              system/priv-app/PackageInstaller/PackageInstaller.apk \
              system/system_ext/priv-app/DroidTvSettings/DroidTvSettings.apk; do
    jf_conflict "$_rel" && _skip=1
  done
  if [ "$_skip" = "1" ]; then
    jf_warn "firmware patch skipped: another module replaces the same binaries"
  else
    stage_tree "fw/$FW/system" "system"
    jf_note "firmware patch staged for $FW"
  fi
fi

# --- debloat (legacy = exact v1.39 list, custom = allowlisted names) ------
if [ "$P_DEBLOAT" = "legacy" ] || [ "$P_DEBLOAT" = "custom" ]; then
  if [ "$P_DEBLOAT" = "legacy" ]; then
    _list=$(cat "$JF_PAYLOAD/k200a/debloat.allowlist")
  else
    _list=""
    for _name in $(printf '%s' "$P_DEBLOAT_CUSTOM" | tr ',' ' '); do
      if grep -qx "$_name" "$JF_PAYLOAD/k200a/debloat.allowlist"; then
        _list="$_list $_name"
      else
        jf_warn "debloat_custom: '$_name' is not an allowlisted component; ignored"
      fi
    done
  fi
  _n=0
  for _name in $_list; do
    if stage_file "k200a/system/priv-app/$_name/.replace" "system/priv-app/$_name/.replace"; then
      _n=$((_n + 1))
    fi
  done
  jf_note "debloat: $_n package(s) hidden"
fi

[ "$P_KEYLAYOUT" = "vendor" ] && stage_tree "k200a/system/usr" "system/usr"
[ "$P_TELEMETRY" = "on" ] && stage_file "k200a/system/etc/hosts" "system/etc/hosts"
[ "$P_BOOTART" = "atv11" ] && stage_file "k200a/system/media/bootanimation.zip" "system/media/bootanimation.zip"
[ "$P_CHIME" = "off" ] && stage_file "k200a/system/media/sleep_wakeup_sound.mp3" "system/media/sleep_wakeup_sound.mp3"

# Overlays patch resources of the *patched* TvSettings, so they only ship with it.
if [ "$INSTALL_FW" = "1" ] && [ -n "$FW" ]; then
  stage_tree "k200a/system/product/overlay" "system/product/overlay"
fi

# --- bundled helper apps --------------------------------------------------
# A helper that is already installed from another signer is never replaced.
stage_helper() {  # $1 dir name, $2 package id
  _prov=$(jf_pkg_provider "$2")
  case "$_prov" in
    user)
      jf_warn "package $2 is installed as a user app; not replacing it with a system copy"
      return 1 ;;
    updated)
      jf_warn "package $2 is an updated system app; leaving the installed copy alone"
      return 1 ;;
  esac
  stage_tree "helpers/system/app/$1" "system/app/$1"
}

if [ "$P_YOUTUBE" = "bridge" ]; then
  _yt_path=$(jf_pm path com.google.android.youtube.tv | head -n 1 | tr -d '\r')
  case "$_yt_path" in
    *YouTubeTVBridge*) stage_helper YouTubeTVBridge com.google.android.youtube.tv ;;
    "") stage_helper YouTubeTVBridge com.google.android.youtube.tv ;;
    package:/system/*|package:/product/*)
      stage_helper YouTubeTVBridge com.google.android.youtube.tv ;;
    *) jf_warn "YouTube TV is provided by $_yt_path; bridge not installed" ;;
  esac
elif [ "$P_YOUTUBE" = "auto" ]; then
  _yt_path=$(jf_pm path com.google.android.youtube.tv | head -n 1 | tr -d '\r')
  case "$_yt_path" in
    *YouTubeTVBridge*) stage_helper YouTubeTVBridge com.google.android.youtube.tv ;;
  esac
fi

[ "$P_BTAUDIO" = "auto" ] && stage_helper JioBtAudioHelper com.jiofix.btaudio
[ "$P_BTTOGGLE" = "on" ] && stage_helper BluetoothToggle com.sahil.btshortcut

# --- system.prop ----------------------------------------------------------
PROPS=""
[ "$P_BOOTVIDEO" = "on" ] && PROPS="${PROPS}persist.vendor.media.bootvideo=0
"
[ "$P_BTAUDIO" = "auto" ] && PROPS="${PROPS}ro.audio.flinger_standbytime_ms=60000
"
if [ -n "$PROPS" ]; then
  printf '%s' "$PROPS" > "$MODROOT/system.prop"
else
  rm -f "$MODROOT/system.prop"
fi

# --- record plan, then drop install-time only material --------------------
printf '%s\n' "$PLAN" > "$PLANFILE"
jf_plan_get "$PLANFILE" profile >/dev/null 2>&1 || true

jf_mkdirs "$JF_DATA_DIR"
{ printf 'id=%s\n' "$(jf_conf_get "$PROFILE" id)"
  printf 'installed_at=%s\n' "$(date +%s 2>/dev/null)"
  printf 'plan_schema=1\n'
} > "$JF_DATA_DIR/installed.conf"

# Restore kit: survives module removal so the journal can still be applied.
jf_mkdirs "$JF_DATA_DIR/restore/lib"
cp -f "$MODROOT/lib/common.sh" "$MODROOT/lib/profile.sh" "$MODROOT/lib/guard.sh" \
      "$JF_DATA_DIR/restore/lib/" 2>/dev/null || true
cp -f "$MODROOT/bin/jio-fixes" "$JF_DATA_DIR/restore/jio-fixes" 2>/dev/null || \
  { mkdir -p "$JF_DATA_DIR/restore"; cp -f "$MODROOT/bin/jio-fixes" "$JF_DATA_DIR/restore/jio-fixes"; }
cp -f "$MODROOT/plan.conf" "$JF_DATA_DIR/restore/plan.conf" 2>/dev/null || true
chmod 0755 "$JF_DATA_DIR/restore/jio-fixes" 2>/dev/null || true

rm -rf "$MODROOT/payload" "$MODROOT/profiles" "$MODROOT/.identity" \
       "$MODROOT/src" "$MODROOT/tests" "$MODROOT/docs" "$MODROOT/tools" \
       "$MODROOT/.github" "$MODROOT/README.md" "$MODROOT/CHANGELOG.md" \
       "$MODROOT/.gitattributes" "$MODROOT/.gitignore" "$MODROOT/.git"

# Only invalidate caches for content we actually staged.
if [ -d "$MODROOT/system" ]; then
  rm -rf /data/system/package_cache/* 2>/dev/null || true
  rm -f /data/dalvik-cache/*/*services.jar* /data/dalvik-cache/*/*PackageInstaller* \
        /data/dalvik-cache/*/*DroidTvSettings* /data/dalvik-cache/*/*JioBtAudioHelper* \
        /data/dalvik-cache/*/*YouTubeTVBridge* /data/dalvik-cache/*/*BluetoothToggle* 2>/dev/null || true
  rm -f /data/resource-cache/*Overlay* 2>/dev/null || true
fi

set_perm_recursive "$MODROOT" 0 0 0755 0644
set_perm "$MODROOT/customize.sh" 0 0 0755
set_perm "$MODROOT/post-fs-data.sh" 0 0 0755
set_perm "$MODROOT/service.sh" 0 0 0755
set_perm "$MODROOT/uninstall.sh" 0 0 0755
set_perm "$MODROOT/fix_mgm.sh" 0 0 0755
[ -f "$MODROOT/bin/jio-fixes" ] && set_perm "$MODROOT/bin/jio-fixes" 0 0 0755
[ -f "$MODROOT/plan.conf" ] && set_perm "$MODROOT/plan.conf" 0 0 0750 0640
[ -f "$MODROOT/system/system_ext/etc/selinux/system_ext_mac_permissions.xml" ] && \
  chcon u:object_r:mac_perms_file:s0 \
    "$MODROOT/system/system_ext/etc/selinux/system_ext_mac_permissions.xml" 2>/dev/null || true

if [ -s "$CONFLICTS" ]; then
  jf_note "conflicts (skipped, nothing overwritten):"
  while IFS= read -r _c; do jf_note "  $_c"; done < "$CONFLICTS"
fi

jf_note "done. reboot to apply; boot scripts obey plan.conf."
jf_note "status:  sh /data/adb/modules/jio-fixes/bin/jio-fixes status"
jf_note "restore: sh /data/adb/modules/jio-fixes/bin/jio-fixes restore --dry-run"
