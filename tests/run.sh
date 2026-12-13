#!/bin/bash
# Host test-suite for the module. No device, no root, no network.
#   bash tests/run.sh            # all cases
#   bash tests/run.sh -k c200a   # filter by name
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap '[ "${KEEP:-0}" = 1 ] || rm -rf "$WORK"; [ "${KEEP:-0}" = 1 ] && echo "kept: $WORK" >&2' EXIT

PASS=0; FAIL=0; FAILED=""
FILTER=""
[ "${1:-}" = "-k" ] && FILTER=${2:-}

ok()   { PASS=$((PASS+1)); printf '  \033[32mok\033[0m   %s\n' "$1"; }
bad()  { FAIL=$((FAIL+1)); FAILED="$FAILED\n  $CASE: $1"; printf '  \033[31mFAIL\033[0m %s\n' "$1"; }
check(){ if eval "$2"; then ok "$1"; else bad "$1  [$2]"; fi; }
skip() { printf '  \033[33mskip\033[0m %s\n' "$1"; }

# ---------------------------------------------------------------- stubs ----
make_stubs() {
  local b="$1"
  mkdir -p "$b"
  cat > "$b/getprop" <<'EOF'
#!/bin/sh
[ -f "${JF_PROPS_FILE:-}" ] || exit 0
sed -n "s/^$1=//p" "$JF_PROPS_FILE" | head -n 1
EOF
  cat > "$b/pm" <<'EOF'
#!/bin/sh
db=${JF_PKG_DB:-}; st=${JF_PM_STATE:-/dev/null}
hits() { awk -F'|' -v p="$1" '$1==p {print $3}' "$db" 2>/dev/null; }
case "$1" in
  path) printf '%s\n' "$(hits "$2" | head -n 1)" ;;
  list)
    shift
    if [ "${1:-}" = "packages" ] && [ "${2:-}" = "-d" ]; then
      while IFS='|' read -r p _ _; do grep -qx "$p" "$st" 2>/dev/null && echo "package:$p"; done < "$db"
    else
      awk -F'|' '{print "package:"$1}' "$db" 2>/dev/null
    fi ;;
  dump) grep -q "^$2|updated" "$db" 2>/dev/null && echo "UPDATED_SYSTEM_APP" ;;
  enable) grep -vx "$2" "$st" > "$st.t" 2>/dev/null; mv "$st.t" "$st" 2>/dev/null ;;
  disable-user) shift; [ "$1" = "--user" ] && shift 2; grep -qx "$2" "$st" 2>/dev/null || echo "$2" >> "$st" ;;
  grant) : ;;
  install-existing) : ;;
esac
exit 0
EOF
  cat > "$b/settings" <<'EOF'
#!/bin/sh
db=${JF_SETTINGS_DB:-/dev/null}; k="$2/$3"
case "$1" in
  get) v=$(awk -F'=' -v k="$k" '$1==k {print substr($0, length(k)+2); exit}' "$db" 2>/dev/null); printf '%s\n' "${v:-null}" ;;
  put) touch "$db"; grep -v "^$k=" "$db" > "$db.t" 2>/dev/null; printf '%s=%s\n' "$k" "$4" >> "$db.t"; mv "$db.t" "$db" ;;
  delete) touch "$db"; grep -v "^$k=" "$db" > "$db.t" 2>/dev/null; mv "$db.t" "$db" ;;
esac
exit 0
EOF
  cat > "$b/cmd" <<'EOF'
#!/bin/sh
case "$1" in
  package) [ "$2" = "resolve-activity" ] && printf 'priority=0\ncom.techpp.glass/.HomeActivity\n' ;;
  role) echo "cmd-role $*" >> "${JF_CMD_LOG:-/dev/null}" ;;
  uimode) : ;;
esac
exit 0
EOF
  cat > "$b/dumpsys" <<'EOF'
#!/bin/sh
case "$1" in
  role) cat "${JF_ROLE_DB:-/dev/null}" 2>/dev/null ;;
  package) grep -q "^$2|updated" "${JF_PKG_DB:-}" 2>/dev/null && echo UPDATED_SYSTEM_APP ;;
esac
exit 0
EOF
  printf '#!/bin/sh\nexit 0\n' > "$b/am"
  printf '#!/bin/sh\nexit 0\n' > "$b/appops"
  printf '#!/bin/sh\nexit 0\n' > "$b/stop"
  printf '#!/bin/sh\nexit 0\n' > "$b/setprop"
  printf '#!/bin/sh\nexit 0\n' > "$b/log"
  printf '#!/bin/sh\nexit 0\n' > "$b/chcon"
  printf '#!/bin/sh\nexit 0\n' > "$b/pidof"
  printf '#!/bin/sh\nprintf "%%s\\n" "$@"\n' > "$b/ui_print"
  printf '#!/bin/sh\necho "ABORT: $*" >&2\nexit 1\n' > "$b/abort"
  printf '#!/bin/sh\nexit 0\n' > "$b/set_perm"
  printf '#!/bin/sh\nexit 0\n' > "$b/set_perm_recursive"
  # mkswap / swapon / swapoff fakes that also edit the fake /proc/swaps
  cat > "$b/swapoff" <<'EOF'
#!/bin/sh
p="${JF_SYSFS}/proc/swaps"
[ -f "$p" ] || exit 0
grep -v zram0 "$p" > "$p.t" && mv "$p.t" "$p"
exit 0
EOF
  cat > "$b/swapon" <<'EOF'
#!/bin/sh
p="${JF_SYSFS}/proc/swaps"
sz=$(cat "${JF_SYSFS}/sys/block/zram0/disksize" 2>/dev/null || echo 0)
echo "/dev/block/zram0 partition $((sz/1024)) 0 -2" >> "$p"
exit 0
EOF
  printf '#!/bin/sh\nexit 0\n' > "$b/mkswap"
  cat > "$b/sha256sum" <<'EOF'
#!/bin/sh
case "$1" in
  -c) shift; exec shasum -a 256 -c "$@" ;;
  *) exec shasum -a 256 "$@" ;;
esac
EOF
  chmod +x "$b"/*
}

# -------------------------------------------------------------- sandbox ----
sandbox() {   # $1 = case name -> sets SB, MOD, env files
  SB="$WORK/$1"; mkdir -p "$SB"
  MOD="$SB/mod"
  mkdir -p "$MOD"
  ( cd "$ROOT" && tar -cf - \
      --exclude .git --exclude tests --exclude dist --exclude .github \
      --exclude docs --exclude tools --exclude '.preview' . ) | ( cd "$MOD" && tar -xf - )
  make_stubs "$SB/bin"
  : > "$SB/props"; : > "$SB/packages"; : > "$SB/settings"; : > "$SB/pmstate"
  mkdir -p "$SB/sys/sys/block/zram0" "$SB/sys/sys/devices/system/cpu/cpufreq/policy0/schedutil" "$SB/sys/proc"
  export PATH="$SB/bin:$PATH"
  export MODPATH="$MOD" JF_DATA_DIR="$SB/data" JF_PROPS_FILE="$SB/props" \
         JF_PKG_DB="$SB/packages" JF_SETTINGS_DB="$SB/settings" \
         JF_PM_STATE="$SB/pmstate" JF_SYSFS="$SB/sys" JF_CMD_LOG="$SB/cmd.log"
  export JF_CONFIG="$SB/config.conf" JF_MODDIR="$MOD" JF_MKSWAP="$SB/bin/mkswap" \
         JF_SWAPON="$SB/bin/swapon" JF_SWAPOFF="$SB/bin/swapoff"
  rm -f "$JF_CONFIG"
}

props() { printf '%s\n' "$@" > "$JF_PROPS_FILE"; }
pkg()   { printf '%s|%s|%s\n' "$1" "$2" "$3" >> "$JF_PKG_DB"; }
cfg()   { printf '%s\n' "$@" > "$JF_CONFIG"; }

install_run() { ( cd "$MOD" && sh customize.sh ) > "$SB/install.log" 2>&1; echo $?; }
service_run() { ( cd "$MOD" && sh service.sh ) > "$SB/service.log" 2>&1; echo $?; }
boot_run()    { ( cd "$MOD" && sh post-fs-data.sh ) > "$SB/boot.log" 2>&1; echo $?; }
planval()     { awk -F= -v k="$1" '$1==k {print substr($0, length(k)+2); exit}' "$MOD/plan.conf" 2>/dev/null; }

want() { [ -f "$MOD/system/$1" ]; }
nowant() { [ ! -e "$MOD/system/$1" ]; }

# --------------------------------------------------------------- cases -----
K200A=( "ro.product.model=JMSK200A" "ro.build.display.id=JioSTB-JMSK200A-23.1.11"
        "ro.build.version.sdk=30" "ro.product.cpu.abi=armeabi-v7a" "ro.product.device=MSTB"
        "sys.boot_completed=1" )
C200A=( "ro.product.model=JMSC200A" "ro.build.display.id=JioSTB-JMSC200A-25.1.9"
        "ro.build.version.sdk=30" "ro.product.cpu.abi=armeabi-v7a" "ro.product.device=MSTB"
        "sys.boot_completed=1" )

case_k200a_default() {
  CASE="k200a-default"; sandbox "$CASE"; props "${K200A[@]}"
  pkg com.google.android.youtube.tv system /product/app/YouTubeTV/YouTubeTV.apk
  local rc; rc=$(install_run)
  check "install succeeds" "[ $rc -eq 0 ]"
  check "profile resolved" "[ \"\$(planval profile)\" = jmsk200a-23.1.11 ]"
  check "firmware staged" "want framework/services.jar"
  check "settings apk staged" "want system_ext/priv-app/DroidTvSettings/DroidTvSettings.apk"
  check "packageinstaller staged" "want priv-app/PackageInstaller/PackageInstaller.apk"
  check "37 priv-app markers (36 debloat + installer)" "[ \$(find \"$MOD/system/priv-app\" -name .replace | wc -l) -eq 37 ]"
  check "hosts staged" "want etc/hosts"
  check "bootanim staged" "want media/bootanimation.zip"
  check "keylayouts staged" "want usr/keylayout/Vendor_2717_Product_32b9.kl"
  check "overlays staged" "want product/overlay/TvSettingsOverlay.apk"
  check "bt helper staged" "want app/JioBtAudioHelper/JioBtAudioHelper.apk"
  check "official youtube preserved" "nowant app/YouTubeTVBridge/YouTubeTVBridge.apk"
  check "system.prop has bootvideo+flinger" "grep -q bootvideo \"$MOD/system.prop\" && grep -q flinger \"$MOD/system.prop\""
  check "payload removed" "[ ! -d \"$MOD/payload\" ]"
  check "plan records legacy debloat" "[ \"\$(planval debloat)\" = legacy ]"
  check "restore kit installed" "[ -x \"$SB/data/restore/jio-fixes\" ]"
}

case_c200a_default() {
  CASE="c200a-default"; sandbox "$CASE"; props "${C200A[@]}"
  pkg com.google.android.youtube.tv system /system/priv-app/YouTubeTV/YouTubeTV.apk
  pkg com.techpp.glass user /data/app/~~x/com.techpp.glass-x/base.apk
  local rc; rc=$(install_run)
  check "install succeeds" "[ $rc -eq 0 ]"
  check "profile resolved" "[ \"\$(planval profile)\" = jmsc200a-25.1.9 ]"
  check "no firmware staged" "[ \"\$(planval install_fw)\" = 0 ] && [ ! -e \"$MOD/system/framework\" ]"
  check "no system tree at all" "[ ! -d \"$MOD/system\" ]"
  check "no system.prop" "[ ! -f \"$MOD/system.prop\" ]"
  check "stock defaults" "[ \"\$(planval home)\" = keep ] && [ \"\$(planval youtube)\" = preserve ] && [ \"\$(planval debloat)\" = none ] && [ \"\$(planval cpu)\" = stock ] && [ \"\$(planval zram)\" = stock ] && [ \"\$(planval inactivity)\" = keep ]"
  check "plan present for boot scripts" "[ -f \"$MOD/plan.conf\" ]"
  check "python sources not shipped" "[ ! -d \"$MOD/src\" ] && [ ! -d \"$MOD/tests\" ]"
}

case_c200a_optin() {
  CASE="c200a-optin"; sandbox "$CASE"; props "${C200A[@]}"
  pkg com.techpp.glass user /data/app/~~x/com.techpp.glass-x/base.apk
  cfg "home=talkies" "zram=lz4_768" "cpu=schedutil_500" "keylayout=vendor" \
      "bt_audio=auto" "debloat=custom" "debloat_custom=JioAdsPushService JioStore NotARealApp"
  local rc; rc=$(install_run)
  check "install succeeds" "[ $rc -eq 0 ]"
  check "home honored" "[ \"\$(planval home)\" = talkies ]"
  check "cpu honored" "[ \"\$(planval cpu)\" = schedutil_500 ]"
  check "unsupported keylayout capped to none" "[ \"\$(planval keylayout)\" = none ] && grep -q 'keylayout' \"$SB/install.log\""
  check "unvalidated bt_audio capped to off" "[ \"\$(planval bt_audio)\" = off ]"
  check "only allowlisted debloat staged" "[ \$(find \"$MOD/system/priv-app\" -name .replace | wc -l) -eq 2 ] && want priv-app/JioStore/.replace && nowant priv-app/AKA/.replace"
  check "capped bt_audio means no helper" "nowant app/JioBtAudioHelper/JioBtAudioHelper.apk"
}

case_unsupported() {
  CASE="unsupported"; sandbox "$CASE"
  props "ro.product.model=JMSB200A" "ro.build.display.id=JioSTB-JMSB200A-25.1.9" \
        "ro.build.version.sdk=30" "ro.product.cpu.abi=armeabi-v7a"
  local rc; rc=$(install_run)
  check "install refuses" "[ $rc -ne 0 ]"
  check "nothing staged" "[ ! -f \"$MOD/plan.conf\" ] && [ ! -d \"$MOD/system\" ]"
  check "explains why" "grep -q 'unsupported device' \"$SB/install.log\""
}

case_near_match() {
  CASE="near-match"; sandbox "$CASE"
  props "ro.product.model=JMSK200A" "ro.build.display.id=JioSTB-JMSK200A-23.1.110" \
        "ro.build.version.sdk=30" "ro.product.cpu.abi=armeabi-v7a"
  local rc; rc=$(install_run)
  check "longer version string is not a prefix match" "[ $rc -ne 0 ]"
}

case_empty_identity() {
  CASE="empty-identity"; sandbox "$CASE"
  props "ro.product.model=JMSC200A"
  local rc; rc=$(install_run)
  check "incomplete identity refuses" "[ $rc -ne 0 ] && grep -q 'incomplete' \"$SB/install.log\""
}

case_bad_config() {
  CASE="bad-config"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "unknown_key=1" 'home=$(reboot)' "home=talkies" "home=stock" "debloat=../../etc"
  local rc; rc=$(install_run)
  check "install still succeeds" "[ $rc -eq 0 ]"
  check "rejected file falls back to defaults" "[ \"\$(planval config_ok)\" = 0 ] && [ \"\$(planval home)\" = keep ]"
  check "removal of rejected file means defaults" "grep -q 'config' \"$SB/install.log\""
}

case_conflict() {
  CASE="conflict"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "telemetry_block=on" "debloat=custom" "debloat_custom=JioStore"
  mkdir -p "$WORK/$CASE/othermod/system/etc" "$WORK/$CASE/othermod/system/priv-app/JioStore"
  echo "127.0.0.1 localhost" > "$WORK/$CASE/othermod/system/etc/hosts"
  : > "$WORK/$CASE/othermod/system/priv-app/JioStore/.replace"
  printf 'id=othermod\nversion=1\n' > "$WORK/$CASE/othermod/module.prop"
  # the code scans /data/adb/modules, so emulate by running with a fake root
  sed -i.bak "s#for _d in /data/adb/modules/\* /data/adb/modules_update/\*#for _d in ${WORK}/${CASE}/othermod#" "$MOD/customize.sh"
  local rc; rc=$(install_run)
  check "install continues" "[ $rc -eq 0 ]"
  check "hosts skipped" "nowant etc/hosts"
  check "marker skipped" "nowant priv-app/JioStore/.replace"
  check "conflict reported" "grep -q 'othermod' \"$MOD/conflicts.txt\""
}

case_youtube() {
  CASE="youtube-bridge"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "youtube=bridge"
  pkg com.google.android.youtube.tv system /system/priv-app/YouTubeTV/YouTubeTV.apk
  local rc; rc=$(install_run)
  check "bridge not forced over official app" "nowant app/YouTubeTVBridge/YouTubeTVBridge.apk"

  CASE="youtube-auto-ours"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "youtube=auto"
  pkg com.google.android.youtube.tv system /system/app/YouTubeTVBridge/YouTubeTVBridge.apk
  rc=$(install_run)
  check "existing bridge is preserved on upgrade" "want app/YouTubeTVBridge/YouTubeTVBridge.apk"

  CASE="youtube-user"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "youtube=bridge"
  pkg com.google.android.youtube.tv user /data/app/~~y/com.google.android.youtube.tv-y/base.apk
  rc=$(install_run)
  check "user-installed provider is never replaced" "[ $rc -eq 0 ] && nowant app/YouTubeTVBridge/YouTubeTVBridge.apk"
}

# --- service behaviour -----------------------------------------------------
seed_kernel() {  # $1 size  $2 comp  $3 swap-used-kB
  printf '805306368\n' > "$SB/sys/sys/block/zram0/disksize" 2>/dev/null || true
  printf '%s\n' "$1" > "$SB/sys/sys/block/zram0/disksize"
  printf '[lz4] lzo lzo-rle lz4hc\n' > /dev/null
  printf '%s\n' "$2" > "$SB/sys/sys/block/zram0/comp_algorithm"
  printf 'schedutil\n' > "$SB/sys/sys/devices/system/cpu/cpufreq/policy0/scaling_governor"
  printf '100000\n' > "$SB/sys/sys/devices/system/cpu/cpufreq/policy0/scaling_min_freq"
  printf '100000 300000 500000 800000 1200000 1600000 2000000\n' \
    > "$SB/sys/sys/devices/system/cpu/cpufreq/policy0/scaling_available_frequencies"
  if [ "${3:-0}" -gt 0 ]; then
    echo "/dev/block/zram0 partition 786428 $3 -2" > "$SB/sys/proc/swaps"
  else
    : > "$SB/sys/proc/swaps"
  fi
}

case_service_busy_swap() {
  CASE="service-busy-swap"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "zram=lz4_768" "cpu=schedutil_500" "animations=0.5"
  install_run >/dev/null
  seed_kernel 1073741824 "[lz4] lzo lzo-rle lz4hc" 400000
  local rc; rc=$(service_run)
  check "service exits cleanly" "[ $rc -eq 0 ]"
  check "live swap was not reset" "[ \"\$(cat \"$SB/sys/sys/block/zram0/disksize\")\" = 1073741824 ]"
  check "deferral recorded" "grep -q 'skipped' \"$SB/data/state/last-run.txt\""
  check "cpu floor raised" "[ \"\$(cat \"$SB/sys/sys/devices/system/cpu/cpufreq/policy0/scaling_min_freq\")\" = 500000 ]"
  check "animation settings journaled" "grep -q 'window_animation_scale' \"$SB/data/state/journal.tsv\""
}

case_service_resize() {
  CASE="service-resize"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "zram=lz4_768"
  install_run >/dev/null
  seed_kernel 1073741824 "[lzo] lz4 lz4hc" 0
  local rc; rc=$(service_run)
  check "service exits cleanly" "[ $rc -eq 0 ]"
  check "zram resized to 768 MiB" "[ \"\$(cat \"$SB/sys/sys/block/zram0/disksize\")\" = 805306368 ]"
  check "lz4 selected" "grep -q lz4 \"$SB/sys/sys/block/zram0/comp_algorithm\""
  check "swap active again" "grep -q zram0 \"$SB/sys/proc/swaps\""
}

case_service_no_plan() {
  CASE="service-no-plan"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "animations=0.5"
  install_run >/dev/null
  rm -f "$MOD/plan.conf"
  : > "$JF_SETTINGS_DB"
  local rc; rc=$(service_run)
  check "service exits without changes" "[ $rc -eq 0 ] && [ ! -s \"$JF_SETTINGS_DB\" ]"
  check "warns about the missing plan" "grep -q 'plan.conf missing' \"$SB/service.log\""
}

case_guard() {
  CASE="guard"; sandbox "$CASE"; props "${C200A[@]}"
  install_run >/dev/null
  for i in 1 2 3; do
    printf 'boot-%s\n' "$i" > "$SB/sys/boot_id"
    sed -i.bak "s#cat /proc/sys/kernel/random/boot_id 2>/dev/null#cat ${SB}/sys/boot_id 2>/dev/null#" "$MOD/lib/guard.sh"
    boot_run >/dev/null
  done
  check "counter reached 3" "[ \"\$(cat \"$SB/data/state/boot.count\")\" = 3 ]"
  check "module still enabled" "[ ! -f \"$MOD/disable\" ]"
  printf 'boot-4\n' > "$SB/sys/boot_id"
  boot_run >/dev/null
  check "fourth attempt disables only this module" "[ -f \"$MOD/disable\" ]"
  check "guard reason logged" "grep -q 'disabling jio-fixes' \"$SB/boot.log\""
}

case_restore() {
  CASE="restore"; sandbox "$CASE"; props "${C200A[@]}"
  cfg "animations=0.5" "cec=on" "inactivity=off"
  install_run >/dev/null
  seed_kernel 805306368 "[lz4] lzo" 1000
  printf 'global/hdmi_control_enabled=0\n' > "$JF_SETTINGS_DB"
  service_run >/dev/null
  check "settings applied" "grep -qx 'global/hdmi_control_enabled=1' \"$JF_SETTINGS_DB\""
  check "journal captured originals" "grep -q 'global.hdmi_control_enabled.0.1' <(tr '\\t' '.' < \"$SB/data/state/journal.tsv\")"
  # a later user edit must survive restore
  sed -i.bak 's/^global\/window_animation_scale=.*/global\/window_animation_scale=1.0/' "$JF_SETTINGS_DB"
  local rc; rc=$(cd "$MOD" && sh bin/jio-fixes restore --dry-run) > "$SB/restore.log" 2>&1; rc=$?
  check "dry-run succeeds" "[ $rc -eq 0 ]"
  check "dry-run changed nothing" "grep -qx 'global/hdmi_control_enabled=1' \"$JF_SETTINGS_DB\""
  ( cd "$MOD" && sh bin/jio-fixes restore ) > "$SB/restore2.log" 2>&1
  check "cec restored to 0" "grep -qx 'global/hdmi_control_enabled=0' \"$JF_SETTINGS_DB\""
  check "absent key deleted, not set to null" "! grep -q 'jio_inactivity_dismiss' \"$JF_SETTINGS_DB\""
  check "user-edited scale kept" "grep -qx 'global/window_animation_scale=1.0' \"$JF_SETTINGS_DB\""
}

case_packer() {
  CASE="packer"; sandbox "$CASE"
  local out; out=$(cd "$MOD" && python3 src/pack_module.py 2>&1)
  check "packer builds" "[ -f \"$MOD/dist/jio-fixes.zip\" ]"
  check "no dev material shipped" "! unzip -l \"$MOD/dist/jio-fixes.zip\" | grep -qE 'tests/|docs/|src/|tools/|README'"
  check "payload shipped" "unzip -l \"$MOD/dist/jio-fixes.zip\" | grep -q 'payload/fw/23.1.11/system/framework/services.jar'"
  check "manifest generated" "unzip -l \"$MOD/dist/jio-fixes.zip\" | grep -q MANIFEST.sha256"
  check "scripts are LF" "unzip -p \"$MOD/dist/jio-fixes.zip\" customize.sh | grep -qv $'\\r'"
}

ALL="k200a_default c200a_default c200a_optin unsupported near_match empty_identity bad_config conflict youtube service_busy_swap service_resize service_no_plan guard restore packer"
for c in $ALL; do
  if [ -n "$FILTER" ] && ! printf '%s' "$c" | grep -q "$FILTER"; then continue; fi
  printf '\n\033[1m%s\033[0m\n' "$c"
  "case_$c"
done

printf '\n---------------------------------------------\n'
printf 'passed: %d  failed: %d\n' "$PASS" "$FAIL"
if [ "$FAIL" -gt 0 ]; then printf 'failures:%b\n' "$FAILED"; exit 1; fi
