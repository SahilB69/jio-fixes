#!/bin/sh
# tools/preview.sh — read-only preflight, safe to run on any box.
#
#   tools/preview.sh --serial 192.168.1.50:5555
#   tools/preview.sh --local                 # use this host's getprop (tests)
#   tools/preview.sh --serial ... --config candidate.conf
#
# It reads properties, package paths, settings, modules and procfs. It never
# pushes, installs, remounts, writes settings, clears caches or reboots.

set -u
HERE=$(cd "$(dirname "$0")/.." && pwd)
SERIAL=""
LOCAL=0
CFG=""

while [ $# -gt 0 ]; do
  case "$1" in
    --serial) SERIAL=$2; shift 2 ;;
    --local) LOCAL=1; shift ;;
    --config) CFG=$2; shift 2 ;;
    -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [ "$LOCAL" = "1" ]; then
  HAVE_SU=0
  r() { sh -c "$1"; }
  rr() { sh -c "$1"; }
  devprop() { getprop "$1" 2>/dev/null; }
else
  command -v adb >/dev/null 2>&1 || { echo "adb not found in PATH" >&2; exit 2; }
  if [ -z "$SERIAL" ]; then
    SERIAL=$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')
    [ -n "$SERIAL" ] || { echo "no device (use --serial)" >&2; exit 2; }
  fi
  r() { adb -s "$SERIAL" shell "$1" 2>/dev/null | tr -d '\r'; }
  devprop() { r "getprop $1"; }
  # /data/adb is root-only; use su when the shell has it, otherwise report unknown.
  HAVE_SU=$(adb -s "$SERIAL" shell "PATH=/debug_ramdisk:/sbin:\$PATH; su -c 'id -u'" 2>/dev/null | tr -d '\r')
  HAVE_SU=$([ "$HAVE_SU" = "0" ] && echo 1 || echo 0)
  rr() {
    if [ "${HAVE_SU:-0}" = "1" ]; then
      adb -s "$SERIAL" shell "PATH=/debug_ramdisk:/sbin:\$PATH; su -c '$1'" 2>/dev/null | tr -d '\r'
    else
      r "$1"
    fi
  }
fi

echo "PREVIEW (read-only)  device: ${SERIAL:-local}"
printf '  model=%s\n  display=%s\n  sdk=%s abi=%s device=%s\n' \
  "$(devprop ro.product.model)" "$(devprop ro.build.display.id)" \
  "$(devprop ro.build.version.sdk)" "$(devprop ro.product.cpu.abi)" \
  "$(devprop ro.product.device)"

# Reuse the module's own detection/resolution code with device properties.
mkdir -p "$HERE/.preview"
cat > "$HERE/.preview/getprop" <<EOF
#!/bin/sh
case "\$1" in
$(for p in ro.product.model ro.build.display.id ro.build.version.sdk ro.product.cpu.abi ro.product.device; do
    printf '  %s) printf "%%s\\\\n" "%s" ;;\n' "$p" "$(devprop "$p")"
  done)
  *) ;;
esac
EOF
chmod +x "$HERE/.preview/getprop"

JF_GETPROP="$HERE/.preview/getprop"
JF_PROFILE_DIR="$HERE/profiles"
JF_PAYLOAD="$HERE/payload"
if [ -n "$CFG" ]; then JF_CONFIG=$CFG; else JF_CONFIG=/nonexistent/jio-fixes.conf; fi
export JF_GETPROP JF_PROFILE_DIR JF_PAYLOAD JF_CONFIG

. "$HERE/lib/common.sh"
. "$HERE/lib/profile.sh"

PROFILE=$(jf_match_profile)
if [ -z "$PROFILE" ]; then
  echo "  result: UNSUPPORTED"
  echo "  reason: $(jf_unsupported_reason)"
  echo "  the installer would abort here with no changes made."
  rm -rf "$HERE/.preview"
  exit 0
fi

echo "  profile: $(jf_conf_get "$PROFILE" id)"
if [ -n "$CFG" ]; then
  echo "  config:  $CFG ($(jf_config_parse "$CFG" >/dev/null 2>&1 && echo valid || echo 'has errors: defaults used'))"
fi
echo

PLAN=$(jf_resolve "$PROFILE" 2>/dev/null)
pg() { printf '%s\n' "$PLAN" | awk -F= -v k="$1" '$1==k {print substr($0, length(k)+2); exit}'; }

printf '  %-16s %-14s %s\n' FEATURE VALUE ACTION
row() { printf '  %-16s %-14s %s\n' "$1" "$2" "$3"; }

row home "$(pg home)" "$([ "$(pg home)" = keep ] && echo 'keep current HOME' || echo 'switch HOME once, verified')"
row youtube "$(pg youtube)" "$([ "$(pg youtube)" = preserve ] && echo 'never replace a YouTube provider' || echo 'bridge only if no other provider')"
row debloat "$(pg debloat)" "$([ "$(pg debloat)" = none ] && echo 'hide nothing' || echo 'journaled package hide, no uninstall')"
row middleware "$(pg keylayout)" "$([ "$(pg keylayout)" = none ] && echo 'no keylayout' || echo 'vendor keylayouts')"
row telemetry "$(pg telemetry_block)" "$([ "$(pg telemetry_block)" = off ] && echo 'hosts untouched' || echo 'OTA/ACS sinkhole hosts')"
row boot_art "$(pg boot_art)" "$([ "$(pg boot_art)" = stock ] && echo 'stock animation' || echo 'ATV11 animation')"
row cpu "$(pg cpu)" "$([ "$(pg cpu)" = stock ] && echo 'governor untouched' || echo 'raise schedutil floor to 500 MHz')"
row zram "$(pg zram)" "$([ "$(pg zram)" = stock ] && echo 'swap untouched' || echo '768 MiB lz4, refused if swap in use')"
row animations "$(pg animations)" "$([ "$(pg animations)" = stock ] && echo 'scales untouched' || echo '0.5x')"
row cec "$(pg cec)" "$([ "$(pg cec)" = stock ] && echo 'CEC untouched' || echo 'CEC on')"
row inactivity "$(pg inactivity)" "$([ "$(pg inactivity)" = keep ] && echo 'no setting' || echo 'suppress Jio inactivity popup')"
row assistant "$(pg assistant)" "$([ "$(pg assistant)" = keep ] && echo 'no role change' || echo 'Katniss role + voice services')"
row adb "$(pg adb_keepalive)" "$([ "$(pg adb_keepalive)" = off ] && echo 'no persistence' || echo 'keep adb enabled')"
row google_fix "$(pg google_fix)" "$([ "$(pg google_fix)" = off ] && echo 'no provider edits' || echo 'repair one known provider layout')"
row bt_audio "$(pg bt_audio)" "$([ "$(pg bt_audio)" = off ] && echo 'stock audio routing' || echo 'BT volume helper app')"

echo
echo "  firmware payload: $(pg install_fw) (fw=$(pg fw))"
echo "  payload present:  $(ls "$HERE/payload" 2>/dev/null | tr '\n' ' ')"
if [ -d "$HERE/payload/k200a/system/priv-app" ]; then
  echo "  hideable packages: $(find "$HERE/payload/k200a/system/priv-app" -name .replace | wc -l | tr -d ' ')"
fi

echo
echo "  current state (read-only):"
for k in /sys/block/zram0/disksize /sys/block/zram0/comp_algorithm \
         /sys/devices/system/cpu/cpufreq/policy0/scaling_governor \
         /sys/devices/system/cpu/cpufreq/policy0/scaling_min_freq; do
  echo "    $k = $(r "cat $k" )"
done
echo "    swap: $(r 'grep zram0 /proc/swaps')"
echo "    home: $(r 'cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME' | tail -n 1)"
echo "  installed modules:"
if [ "${HAVE_SU:-0}" = "1" ]; then
  rr 'for m in /data/adb/modules/*; do [ -d "$m" ] || continue; v=$(sed -n "s/^version=//p" "$m/module.prop" 2>/dev/null | head -n 1); s=""; [ -f "$m/disable" ] && s=" DISABLED"; echo "    $(basename "$m") $v$s"; done'
else
  echo "    (needs root; run adb root or grant su to inspect)"
fi

echo
echo "  conflicting owners of the same paths:"
_found=0
for rel in system/etc/hosts system/media/bootanimation.zip system/product/overlay/TvSettingsOverlay.apk; do
  hits=$(rr "for d in /data/adb/modules/*; do case \$d in */jio-fixes) continue;; esac; [ -e \$d/$rel ] && basename \$d; done")
  [ -n "$hits" ] && { echo "    $rel <- $hits"; _found=1; }
done
[ "$_found" = "0" ] && echo "    none detected"

rm -rf "$HERE/.preview"
echo
echo "preview complete: nothing was changed."
