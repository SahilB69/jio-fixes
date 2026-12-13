#!/system/bin/sh
# Google package provider layout fix.
#
# Owns nothing: it only repairs the layout of a *known* provider module that is
# already installed, and only when plan.conf says google_fix=auto. Multiple
# providers is a conflict, not something to "merge" — we skip and say so.
#
# Fixes applied to a provider, each once and idempotently:
#   * GoogleServicesFramework moved from system_ext/priv-app to product/priv-app
#   * its privapp-permissions block merged into the product allowlist
#   * armeabi-v7a native libraries extracted next to the APK as lib/arm/*.so

jf_google_fix() {
  _providers=""
  for _dir in /data/adb/modules/* /data/adb/modules_update/*; do
    [ -d "$_dir/system" ] || continue
    [ -f "$_dir/module.prop" ] || continue
    _mid=$(sed -n 's/^id=//p' "$_dir/module.prop" | head -n 1 | tr -d '\r')
    case "$_mid" in
      MGM|mgm|MindTheGapps|mindthegapps|jio_gapps_atv) ;;
      *) continue ;;
    esac
    _providers="$_providers $_dir"
  done

  set -- $_providers
  if [ "$#" -eq 0 ]; then
    return 0
  fi
  if [ "$#" -gt 1 ]; then
    jf_warn "google_fix: $# Google modules installed ($*); refusing to touch more than one"
    return 1
  fi

  _mpath=$1
  _changed=0
  jf_note "google_fix: provider $(basename "$_mpath")"

  _gsf_src=""
  for _cand in "$_mpath/system/system_ext/priv-app/GoogleServicesFramework/GoogleServicesFramework.apk" \
               "$_mpath/system/product/priv-app/GoogleServicesFramework/GoogleServicesFramework.apk"; do
    [ -f "$_cand" ] && _gsf_src=$_cand
  done
  _gsf_dst_dir="$_mpath/system/product/priv-app/GoogleServicesFramework"

  case "$_gsf_src" in
    *system_ext*)
      if [ ! -f "$_gsf_dst_dir/GoogleServicesFramework.apk" ]; then
        mkdir -p "$_gsf_dst_dir" || return 1
        if mv "$_gsf_src" "$_gsf_dst_dir/GoogleServicesFramework.apk"; then
          rmdir "$_mpath/system/system_ext/priv-app/GoogleServicesFramework" 2>/dev/null || true
          jf_note "google_fix: moved GoogleServicesFramework to product/priv-app"
          _changed=1
        fi
      fi
      ;;
    "") jf_warn "google_fix: provider has no GoogleServicesFramework.apk" ;;
  esac

  _se="$_mpath/system/system_ext/etc/permissions/privapp-permissions-google-se.xml"
  _pe="$_mpath/system/product/etc/permissions/privapp-permissions-google-p.xml"
  if [ -f "$_se" ] && [ -f "$_pe" ] && ! grep -q 'package="com.google.android.gsf"' "$_pe"; then
    _block=$(sed -n '/<privapp-permissions package="com.google.android.gsf">/,/<\/privapp-permissions>/p' "$_se")
    if [ -n "$_block" ]; then
      GSF_BLOCK="$_block" awk '/<\/permissions>/ { print ENVIRON["GSF_BLOCK"] } { print }' \
        "$_pe" > "$_pe.tmp" && mv "$_pe.tmp" "$_pe" && chmod 0644 "$_pe" && {
          jf_note "google_fix: merged GSF privapp permissions into product XML"
          _changed=1
        }
    fi
  fi

  if command -v unzip >/dev/null 2>&1 || [ -x /data/adb/magisk/busybox ]; then
    _unzip="unzip"
    command -v unzip >/dev/null 2>&1 || _unzip="/data/adb/magisk/busybox unzip"
    for _app in PrebuiltGmsCorePano AndroidMediaShell Katniss Tubesky; do
      _adir="$_mpath/system/product/priv-app/$_app"
      _apk="$_adir/$_app.apk"
      _stamp="$_adir/.libs-extracted"
      [ -f "$_apk" ] || continue
      if [ -f "$_adir/lib/arm/.extracted" ] && [ ! -f "$_stamp" ]; then
        mv "$_adir/lib/arm/.extracted" "$_stamp" 2>/dev/null || true
      fi
      if [ -f "$_stamp" ] && [ "$_stamp" -nt "$_apk" ] && [ -n "$(ls -A "$_adir/lib/arm" 2>/dev/null)" ]; then
        continue
      fi
      mkdir -p "$_adir/lib/arm" || continue
      if $_unzip -oq -j "$_apk" 'lib/armeabi-v7a/*.so' -d "$_adir/lib/arm/" 2>/dev/null; then
        touch "$_stamp" 2>/dev/null || true
        chmod 0755 "$_adir/lib" "$_adir/lib/arm" 2>/dev/null || true
        chmod 0644 "$_adir/lib/arm/"*.so 2>/dev/null || true
        jf_note "google_fix: extracted lib/arm for $_app"
        _changed=1
      else
        jf_warn "google_fix: could not extract lib/arm for $_app; retrying next boot"
      fi
    done
  fi

  if [ "$_changed" = "1" ]; then
    rm -rf /data/system/package_cache/* 2>/dev/null || true
  fi
  return 0
}
