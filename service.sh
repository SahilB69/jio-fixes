#!/system/bin/sh
# service.sh — late_start service, after boot_completed.
#
# Obeys plan.conf written by customize.sh. Missing or unreadable plan => no mutations.
# Every persistent setting is journaled before its first write so `jio-fixes restore`
# can put the device back. Transient kernel tuning is never journaled.

MODDIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -n "$MODDIR" ] || MODDIR=$(dirname "$0")
. "$MODDIR/lib/common.sh"
. "$MODDIR/lib/profile.sh"

PLAN="$MODDIR/plan.conf"
STATUS="$JF_STATE_DIR/last-run.txt"
JF_MKSWAP=${JF_MKSWAP:-mkswap}
JF_SWAPON=${JF_SWAPON:-swapon}
JF_SWAPOFF=${JF_SWAPOFF:-swapoff}

if [ ! -f "$PLAN" ]; then
  jf_warn "plan.conf missing; no changes applied (reinstall the module)"
  exit 0
fi

plan() { jf_plan_get "$PLAN" "$1"; }

APPLIED=""
SKIPPED=""
done_() { APPLIED="$APPLIED $1"; }
skip_() { SKIPPED="$SKIPPED $1($2)"; jf_warn "$1 skipped: $2"; }

# --- boot wait ------------------------------------------------------------
_i=0
while [ "$(jf_getprop sys.boot_completed)" != "1" ]; do
  _i=$((_i + 1))
  [ "$_i" -ge 300 ] && { jf_warn "boot not completed within 300s; exiting without changes"; exit 1; }
  sleep 1
done

# --- features -------------------------------------------------------------
if [ "$(plan provisioning)" = "on" ]; then
  jf_set secure user_setup_complete 1
  jf_set global device_provisioned 1
  jf_set secure tv_user_setup_complete 1
  jf_set global development_settings_enabled 1
  done_ provisioning
fi

if [ "$(plan assistant)" = "katniss" ]; then
  if [ "$(jf_pkg_provider com.google.android.katniss)" = "absent" ]; then
    skip_ assistant "katniss not installed"
  else
    KVIS="com.google.android.katniss/.search.serviceapi.KatnissVoiceInteractionService"
    KREC="com.google.android.katniss/com.google.android.apps.tvsearch.voice.recognition.KatnissRecognitionService"
    jf_pm grant com.google.android.katniss android.permission.RECORD_AUDIO >/dev/null
    if ! jf_dumpsys role | grep -A 3 'name=android.app.role.ASSISTANT' | grep -q 'katniss'; then
      jf_journal_init
      jf_journal_add note role.ASSISTANT "-" "before" "katniss"
      jf_cmd role add-role-holder --user 0 android.app.role.ASSISTANT com.google.android.katniss
    fi
    jf_set secure voice_interaction_service "$KVIS"
    jf_set secure assistant "$KVIS"
    jf_set secure voice_recognition_service "$KREC"
    done_ assistant
  fi
fi

if [ "$(plan cec)" = "on" ]; then
  jf_set global hdmi_control_enabled 1
  done_ cec
fi

if [ "$(plan animations)" = "0.5" ]; then
  jf_set global window_animation_scale 0.5
  jf_set global transition_animation_scale 0.5
  jf_set global animator_duration_scale 0.5
  done_ animations
fi

if [ "$(plan inactivity)" = "off" ]; then
  jf_set global jio_inactivity_config \
    '{"inactivity_status_modified_time":1420050614948,"inactivity_status":false,"inactivity_window_timeout":0}'
  jf_set global jio_inactivity_dismiss 1
  done_ inactivity
fi

if [ "$(plan adb_keepalive)" = "on" ]; then
  jf_set global adb_enabled 1
  [ "$(jf_getprop persist.sys.usb.config)" = "adb" ] || ${JF_SETPROP:-setprop} persist.sys.usb.config adb 2>/dev/null || true
  done_ adb_keepalive
fi

# CPU floor: only raise a policy that is already schedutil, only to a listed frequency.
if [ "$(plan cpu)" = "schedutil_500" ]; then
  _ok=0
  _base=/sys/devices/system/cpu/cpufreq
  for _ppath in "$(jf_syspath "$_base")"/policy*; do
    [ -d "$_ppath" ] || continue
    _rel="$_base/${_ppath##*/}"
    _gov=$(jf_rd "$_rel/scaling_governor")
    [ "$_gov" = "schedutil" ] || continue
    _min=$(jf_rd "$_rel/scaling_min_freq")
    case "$_min" in ''|*[!0-9]*) continue ;; esac
    [ "$_min" -ge 500000 ] && continue
    grep -qw 500000 "$(jf_syspath "$_rel/scaling_available_frequencies")" 2>/dev/null || continue
    jf_wr "$_rel/scaling_min_freq" 500000
    [ "$(jf_rd "$_rel/scaling_min_freq")" = "500000" ] && _ok=1
  done
  if [ "$_ok" = "1" ]; then done_ cpu; else skip_ cpu "no schedutil policy accepted 500 MHz"; fi
fi

# ZRAM: resize only when swap is provably unused; never reset a live swap device.
if [ "$(plan zram)" = "lz4_768" ]; then
  _target=805306368
  _comp=$(jf_rd /sys/block/zram0/comp_algorithm)
  _size=$(jf_rd /sys/block/zram0/disksize)
  _swapped=$(awk '$1 ~ /zram0$/ {print "1"; exit}' "$(jf_syspath /proc/swaps)" 2>/dev/null)
  _used=$(awk '$1 ~ /zram0$/ {print $4+0; exit}' "$(jf_syspath /proc/swaps)" 2>/dev/null)
  [ -n "$_used" ] || _used=0

  if [ -z "$_comp" ]; then
    skip_ zram "no zram device"
  elif ! printf '%s' "$_comp" | grep -q 'lz4'; then
    skip_ zram "kernel does not offer lz4"
  elif [ "$_size" = "$_target" ] && [ "$_swapped" = "1" ] &&
       printf '%s' "$_comp" | grep -q '\[lz4\]' && [ "$_used" -lt 32768 ]; then
    done_ zram
  elif [ "$_swapped" = "1" ] && [ "$_used" -ge 32768 ]; then
    skip_ zram "swap in use (${_used}kB); will retry on a later boot"
  else
    _old=$_size
    _fail=0
    if [ "$_swapped" = "1" ]; then
      $JF_SWAPOFF /dev/block/zram0 >/dev/null 2>&1 || _fail=1
      [ -n "$(awk '$1 ~ /zram0$/ {print "1"}' "$(jf_syspath /proc/swaps)" 2>/dev/null)" ] && _fail=1
    fi
    if [ "$_fail" = "0" ]; then
      jf_wr /sys/block/zram0/reset 1
      jf_wr /sys/block/zram0/comp_algorithm lz4
      jf_wr /sys/block/zram0/disksize "$_target"
      $JF_MKSWAP /dev/block/zram0 >/dev/null 2>&1 || _fail=1
      $JF_SWAPON /dev/block/zram0 >/dev/null 2>&1 || _fail=1
      [ "$(jf_rd /sys/block/zram0/disksize)" = "$_target" ] || _fail=1
      [ -n "$(awk '$1 ~ /zram0$/ {print "1"}' "$(jf_syspath /proc/swaps)" 2>/dev/null)" ] || _fail=1
    fi
    if [ "$_fail" = "0" ]; then
      done_ zram
    else
      # Leave the device with a usable swap if anything above failed.
      [ -n "$_old" ] && [ "$_old" != "0" ] && jf_wr /sys/block/zram0/disksize "$_old"
      $JF_MKSWAP /dev/block/zram0 >/dev/null 2>&1 || true
      $JF_SWAPON /dev/block/zram0 >/dev/null 2>&1 || true
      skip_ zram "relayout failed; original state re-initialised where possible"
    fi
  fi
fi

# Bluetooth helper (only present when the payload was staged by the plan).
if [ "$(plan bt_audio)" = "auto" ] && [ "$(jf_pkg_provider com.jiofix.btaudio)" != "absent" ]; then
  if [ "$(jf_pm list packages -d | tr -d '\r' | grep -cx 'package:com.jiofix.btaudio')" = "1" ]; then
    jf_pm enable com.jiofix.btaudio >/dev/null
  fi
  jf_pm grant com.jiofix.btaudio android.permission.ACCESS_FINE_LOCATION >/dev/null
  jf_pm grant com.jiofix.btaudio android.permission.ACCESS_COARSE_LOCATION >/dev/null
  ${JF_APPOPS:-appops} set com.jiofix.btaudio SYSTEM_ALERT_WINDOW allow >/dev/null 2>&1 || true
  pidof com.jiofix.btaudio >/dev/null 2>&1 || \
    ${JF_AM:-am} start-foreground-service -n com.jiofix.btaudio/.BtAudioService >/dev/null 2>&1 || true
  done_ bt_audio
fi

# Legacy debloat runtime: package state only, journaled, never uninstalled.
if [ "$(plan debloat)" = "legacy" ]; then
  for _pkg in com.omni.simplesetup com.jio.universalsetup com.android.camera2 \
              com.android.deskclock com.android.gallery3d com.android.music \
              com.google.android.feedback com.google.android.syncadapters.calendar \
              com.google.android.tungsten.setupwraith com.droidlogic.mictoggle; do
    [ "$(jf_pkg_provider "$_pkg")" = "absent" ] && continue
    jf_set_pkg_state "$_pkg" disabled
  done
  stop lnt_dtvkit 2>/dev/null || true
  done_ legacy_runtime
fi

# --- health acknowledgment ------------------------------------------------
jf_boot_ack() {
  jf_mkdirs "$JF_STATE_DIR"
  : > "$JF_STATE_DIR/boot.count"
  date +%s > "$JF_STATE_DIR/boot.acked" 2>/dev/null || true
}

_wait_pm=0
while [ "$_wait_pm" -lt 30 ]; do
  jf_pm list packages >/dev/null 2>&1 && break
  _wait_pm=$((_wait_pm + 1))
  sleep 1
done
_home=$(jf_cmd package resolve-activity --brief -c android.intent.category.HOME android.intent.action.MAIN 2>/dev/null | tail -n 1 | tr -d '\r')
if [ -n "$_home" ] && [ "$_home" != "No activity found" ]; then
  jf_boot_ack
else
  jf_warn "home activity did not resolve; boot guard will not be cleared"
fi

jf_mkdirs "$JF_STATE_DIR"
{
  printf 'plan=%s\n' "$(plan profile)"
  printf 'applied=%s\n' "${APPLIED# }"
  printf 'skipped=%s\n' "${SKIPPED# }"
  printf 'finished=%s\n' "$(date +%s 2>/dev/null)"
} > "$STATUS" 2>/dev/null || true

jf_note "applied:${APPLIED:- none}"
[ -n "$SKIPPED" ] && jf_note "skipped:${SKIPPED}"
exit 0
