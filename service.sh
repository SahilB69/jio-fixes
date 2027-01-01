#!/system/bin/sh
# service.sh — runs after boot_completed, applies and persists all core Android TV fixes

MODDIR=${0%/*}

BOOT_WAIT=0
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  [ "$BOOT_WAIT" -ge 300 ] && exit 1
  sleep 1
  BOOT_WAIT=$((BOOT_WAIT + 1))
done

# 0. Performance & ZRAM tuning early after boot (before heavy background apps swap in)
if [ "$(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_governor 2>/dev/null)" = "schedutil" ]; then
  echo 500000 > /sys/devices/system/cpu/cpufreq/policy0/scaling_min_freq 2>/dev/null || true
  echo 1000 > /sys/devices/system/cpu/cpufreq/policy0/schedutil/rate_limit_us 2>/dev/null || true
fi

echo 0 > /proc/sys/vm/page-cluster 2>/dev/null || true
if [ -b /dev/block/zram0 ] && [ -f /sys/block/zram0/disksize ]; then
  ZRAM_TARGET=805306368
  ZRAM_CUR_SIZE=$(cat /sys/block/zram0/disksize 2>/dev/null || echo 0)
  ZRAM_CUR_ALG=$(sed -n 's/.*\[\([^]]*\)\].*/\1/p' /sys/block/zram0/comp_algorithm 2>/dev/null || true)
  ZRAM_HAS_LZ4=0
  if [ -f /sys/block/zram0/comp_algorithm ] && grep -qw lz4 /sys/block/zram0/comp_algorithm 2>/dev/null; then
    ZRAM_HAS_LZ4=1
  fi
  if [ "$ZRAM_CUR_SIZE" != "$ZRAM_TARGET" ] || \
     { [ "$ZRAM_HAS_LZ4" -eq 1 ] && [ "$ZRAM_CUR_ALG" != "lz4" ]; }; then
    swapoff /dev/block/zram0 2>/dev/null || true
    if [ ! -s /proc/swaps ] || ! grep -q '/dev/block/zram0' /proc/swaps 2>/dev/null; then
      echo 1 > /sys/block/zram0/reset 2>/dev/null || true
      if [ "$ZRAM_HAS_LZ4" -eq 1 ]; then
        echo lz4 > /sys/block/zram0/comp_algorithm 2>/dev/null || \
          { [ -n "$ZRAM_CUR_ALG" ] && echo "$ZRAM_CUR_ALG" > /sys/block/zram0/comp_algorithm 2>/dev/null || true; }
      fi
      if ! echo "$ZRAM_TARGET" > /sys/block/zram0/disksize 2>/dev/null && [ "${ZRAM_CUR_SIZE:-0}" -gt 0 ] 2>/dev/null; then
        echo "$ZRAM_CUR_SIZE" > /sys/block/zram0/disksize 2>/dev/null || true
      fi
      mkswap /dev/block/zram0 >/dev/null 2>&1 || true
      swapon /dev/block/zram0 2>/dev/null || true
    fi
  fi
fi

NL="
"
pkg_in() {
  case "$NL$1$NL" in
    *"$NL"package:"$2$NL"*) return 0 ;;
    *) return 1 ;;
  esac
}

ALL_PKGS=$(pm list packages 2>/dev/null | tr -d '\r')
DISABLED_PKGS=$(pm list packages -d 2>/dev/null | tr -d '\r')

# Re-enable JioBtAudioHelper if disabled
if pkg_in "$ALL_PKGS" "com.jiofix.btaudio" && pkg_in "$DISABLED_PKGS" "com.jiofix.btaudio"; then
  pm enable com.jiofix.btaudio 2>/dev/null || true
fi

# One-time permissions & system settings (reset automatically on module upgrade)
if [ ! -f "$MODDIR/.boot_config_applied" ]; then
  if pkg_in "$ALL_PKGS" "com.jiofix.btaudio"; then
    pm grant com.jiofix.btaudio android.permission.ACCESS_FINE_LOCATION 2>/dev/null || true
    pm grant com.jiofix.btaudio android.permission.ACCESS_COARSE_LOCATION 2>/dev/null || true
    appops set com.jiofix.btaudio SYSTEM_ALERT_WINDOW allow 2>/dev/null || true
  fi

  # 1. Provisioning flags & Developer Options (Home key, SetupWraith & Settings fix)
  settings put secure user_setup_complete 1
  settings put global device_provisioned 1
  settings put secure tv_user_setup_complete 1
  settings put global development_settings_enabled 1
  settings put global adb_enabled 1
  USB_CFG=$(getprop persist.sys.usb.config 2>/dev/null | tr -d '\r')
  case "$USB_CFG" in
    *adb*) ;;
    "") setprop persist.sys.usb.config adb 2>/dev/null || true ;;
    *) setprop persist.sys.usb.config "${USB_CFG},adb" 2>/dev/null || true ;;
  esac

  # 2. Voice services (Mic/Voice key fix)
  settings put secure voice_interaction_service \
    com.google.android.katniss/.search.serviceapi.KatnissVoiceInteractionService
  settings put secure assistant \
    com.google.android.katniss/.search.serviceapi.KatnissVoiceInteractionService
  settings put secure voice_recognition_service \
    com.google.android.katniss/com.google.android.apps.tvsearch.voice.recognition.KatnissRecognitionService

  pm grant com.google.android.katniss android.permission.RECORD_AUDIO 2>/dev/null || true

  # 3. HDMI-CEC, Captive Portal & Backdrop Screensaver
  settings put global hdmi_control_enabled 1
  settings put global hdmi_control_auto_device_off_enabled 1
  # Default CEC volume control to off so STB volume keys work on all TVs;
  # users with CEC-volume-capable TVs/AVRs can toggle it in Display & Sound -> HDMI CEC.
  case "$(settings get global hdmi_control_volume_control_enabled 2>/dev/null | tr -d '\r')" in
    0|1) ;;
    *) settings put global hdmi_control_volume_control_enabled 0 ;;
  esac
  settings put global captive_portal_mode 0
  settings put global captive_portal_detection_enabled 0
  settings put global send_action_app_error 0
  settings put secure send_action_app_error 0
  settings put global activity_starts_logging_enabled 0
  case "$(settings get secure ui_night_mode 2>/dev/null | tr -d '\r')" in
    1|2) ;;
    *) cmd uimode night yes 2>/dev/null || settings put secure ui_night_mode 2 ;;
  esac
  if pkg_in "$ALL_PKGS" "com.google.android.backdrop"; then
    settings put global active_dream com.google.android.backdrop/com.google.android.backdrop.Backdrop
    settings put global saved_config_dream com.google.android.backdrop/com.google.android.backdrop.Backdrop
    settings put secure screensaver_components com.google.android.backdrop/com.google.android.backdrop.Backdrop
    settings put secure screensaver_enabled 1
  fi

  # 4. Inactivity timer disable via settings & snappy 0.5x UI animations
  settings put global jio_inactivity_config \
    '{"inactivity_status_modified_time":1420050614948,"inactivity_status":false,"inactivity_window_timeout":0}'
  settings put global jio_inactivity_dismiss 1
  settings put global window_animation_scale 0.5
  settings put global transition_animation_scale 0.5
  settings put global animator_duration_scale 0.5

  touch "$MODDIR/.boot_config_applied" 2>/dev/null || true
fi

# 5. Enable MicBridge accessibility service if installed
if pkg_in "$ALL_PKGS" "dev.dedsec.micbridge"; then
  CUR=$(settings get secure enabled_accessibility_services 2>/dev/null | tr -d '\r')
  case "$CUR" in
    *dev.dedsec.micbridge*) ;;
    ""|null) settings put secure enabled_accessibility_services "dev.dedsec.micbridge/.MicA11yService" ;;
    *) settings put secure enabled_accessibility_services "$CUR:dev.dedsec.micbridge/.MicA11yService" ;;
  esac
  settings put secure accessibility_enabled 1
fi

# 6. Package state enforcement (only toggle if needed)
# Remove any leftover /data/app updates/preinstalls for replaced or Jio launcher bloat
for pkg in \
  com.jio.remote.btserver \
  com.iwedia.ui.rjio.launcher.reliance \
  com.android.app.jio.voiceassist \
  com.jio.store \
  com.jio.screensaver
do
  if pkg_in "$ALL_PKGS" "$pkg"; then
    am force-stop "$pkg" 2>/dev/null || true
    pm uninstall "$pkg" 2>/dev/null || \
      pm disable-user --user 0 "$pkg" 2>/dev/null || true
  fi
done

# Disable remaining MGM/stock apps kept out of .replace
for pkg in \
  com.google.android.tungsten.setupwraith \
  com.google.android.feedback \
  com.google.android.syncadapters.calendar \
  com.droidlogic.mictoggle \
  com.omni.simplesetup \
  com.android.camera2 \
  com.android.deskclock \
  com.android.gallery3d \
  com.jio.universalsetup \
  com.android.music
do
  if pkg_in "$ALL_PKGS" "$pkg" && ! pkg_in "$DISABLED_PKGS" "$pkg"; then
    pm disable-user --user 0 "$pkg" 2>/dev/null || true
    am force-stop "$pkg" 2>/dev/null || true
  fi
done

if [ ! -f "$MODDIR/.packages_restored" ]; then
  for pkg in \
    com.jio.doubletaphome.overlay \
    com.jio.overlay.common \
    com.jio.stb.bluetooth.profile.overlay \
    com.jio.stb.settings.provider.overlay \
    com.jio.tvsettings.overlay \
    com.iwedia.bluetoothconnectionservice
  do
    if pkg_in "$DISABLED_PKGS" "$pkg"; then
      pm enable "$pkg" 2>/dev/null || true
    fi
  done
  touch "$MODDIR/.packages_restored" 2>/dev/null || true
fi

# 7. Wait for dev.bootcomplete=1 & User 0 CE storage unlock (FBE) before touching CE paths or starting services
i=0
while [ "$i" -lt 30 ]; do
  if [ "$(getprop dev.bootcomplete)" = "1" ] && \
     { [ "$(getprop ro.crypto.type)" != "file" ] || [ "$(getprop sys.user.0.ce_available)" = "true" ]; }; then
    break
  fi
  sleep 1
  i=$((i + 1))
done

# 8. Prevent JioUniversalSetup (Kehwin IrDbManager) from self-deleting /data/user/0/com.jio.universalsetup on first run (when enabled)
if pkg_in "$ALL_PKGS" "com.jio.universalsetup" && \
   ! pkg_in "$DISABLED_PKGS" "com.jio.universalsetup"; then
  if [ ! -d /data/user/0/com.jio.universalsetup ]; then
    pm uninstall --user 0 com.jio.universalsetup 2>/dev/null || true
    pm install-existing --user 0 com.jio.universalsetup 2>/dev/null || true
  fi
  if [ -d /data/user/0/com.jio.universalsetup ] && \
     ! grep -q 'name="dbdelete111" value="true"' /data/user/0/com.jio.universalsetup/shared_prefs/irlearn.xml 2>/dev/null; then
    UNI_OWNER=$(stat -c '%u:%g' /data/user/0/com.jio.universalsetup 2>/dev/null || echo "1000:1000")
    mkdir -p /data/user/0/com.jio.universalsetup/shared_prefs
    cat <<'EOF' > /data/user/0/com.jio.universalsetup/shared_prefs/irlearn.xml
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map>
    <boolean name="dbdelete111" value="true" />
</map>
EOF
    chown -R "$UNI_OWNER" /data/user/0/com.jio.universalsetup/shared_prefs
    chmod 0771 /data/user/0/com.jio.universalsetup/shared_prefs
    chmod 0660 /data/user/0/com.jio.universalsetup/shared_prefs/irlearn.xml
    restorecon -R /data/user/0/com.jio.universalsetup/shared_prefs 2>/dev/null || \
      chcon -R u:object_r:system_app_data_file:s0 /data/user/0/com.jio.universalsetup/shared_prefs 2>/dev/null || true
  fi
fi

# 9. Ensure Google Assistant (Katniss) holds android.app.role.ASSISTANT & Voice Interaction settings on every boot
# (RoleManagerService/RoleObserver wipes assistant & voice_interaction_service to "" if ASSISTANT role has no holder)
if pkg_in "$ALL_PKGS" "com.google.android.katniss"; then
  KATNISS_VIS="com.google.android.katniss/.search.serviceapi.KatnissVoiceInteractionService"
  KATNISS_REC="com.google.android.katniss/com.google.android.apps.tvsearch.voice.recognition.KatnissRecognitionService"

  pm grant com.google.android.katniss android.permission.RECORD_AUDIO 2>/dev/null || true

  if ! dumpsys role 2>/dev/null | grep -A 6 'name=android.app.role.ASSISTANT' | grep -q 'holders=.*com\.google\.android\.katniss'; then
    cmd role add-role-holder --user 0 android.app.role.ASSISTANT com.google.android.katniss 2>/dev/null || true
  fi

  [ "$(settings get secure voice_interaction_service 2>/dev/null | tr -d '\r')" = "$KATNISS_VIS" ] || \
    settings put secure voice_interaction_service "$KATNISS_VIS"
  [ "$(settings get secure assistant 2>/dev/null | tr -d '\r')" = "$KATNISS_VIS" ] || \
    settings put secure assistant "$KATNISS_VIS"
  [ "$(settings get secure voice_recognition_service 2>/dev/null | tr -d '\r')" = "$KATNISS_REC" ] || \
    settings put secure voice_recognition_service "$KATNISS_REC"
fi

# 10. Ensure JioBtAudioHelper service is running (Jio + Airtel Omni BT/IR volume auto-switch)
if pkg_in "$ALL_PKGS" "com.jiofix.btaudio" && ! pidof com.jiofix.btaudio >/dev/null 2>&1; then
  am start-foreground-service -n com.jiofix.btaudio/.BtAudioService 2>/dev/null || true
fi

# 11. Stop unused Live TV DTVKit daemon (starts on dev.bootcomplete=1)
stop lnt_dtvkit 2>/dev/null || true

# 12. Ensure ADB stays enabled across reboots without clobbering composite USB modes (e.g. mtp,adb)
[ "$(settings get global adb_enabled 2>/dev/null | tr -d '\r')" = "1" ] || \
  settings put global adb_enabled 1
USB_CFG=$(getprop persist.sys.usb.config 2>/dev/null | tr -d '\r')
case "$USB_CFG" in
  *adb*) ;;
  "") setprop persist.sys.usb.config adb 2>/dev/null || true ;;
  *) setprop persist.sys.usb.config "${USB_CFG},adb" 2>/dev/null || true ;;
esac

# 13. Ensure STREAM_MUSIC has an explicit HDMI (0x400) entry in AudioService's mIndexMap.
# Without volume_music_hdmi persisted, katniss's screen-off ADJUST_MUTE leaves APM 0x400 stuck at
# index 0 (-100 dB) when A2DP disconnects during TV <Standby> and katniss unmutes on wake.
VOL_HDMI=$(settings get system volume_music_hdmi 2>/dev/null | tr -d '\r')
MUSIC_DUMP=$(dumpsys audio 2>/dev/null | sed -n '/^- STREAM_MUSIC:/,/^- /p' | tr -d '\r')
case "$VOL_HDMI" in
  ""|null)
    DEFAULT_VOL=$(printf '%s\n' "$MUSIC_DUMP" | sed -n 's/.*40000000 (default): \([0-9][0-9]*\).*/\1/p' | head -n 1)
    case "$DEFAULT_VOL" in
      ""|0|*[!0-9]*) DEFAULT_VOL=100 ;;
    esac
    settings put system volume_music_hdmi "$DEFAULT_VOL" 2>/dev/null || true
    ;;
esac
if [ -n "$MUSIC_DUMP" ] && \
   printf '%s\n' "$MUSIC_DUMP" | grep -qE '^ *Muted: false$' && \
   printf '%s\n' "$MUSIC_DUMP" | grep -qE '^ *Devices: hdmi$' && \
   ! printf '%s\n' "$MUSIC_DUMP" | grep -q '400 (hdmi):'; then
  CUR_VOL=$(printf '%s\n' "$MUSIC_DUMP" | sed -n 's/.*streamVolume:\([0-9][0-9]*\).*/\1/p' | head -n 1)
  case "$CUR_VOL" in
    ""|0|*[!0-9]*) ;;
    1)
      cmd media_session volume --stream 3 --set 2 >/dev/null 2>&1 || true
      cmd media_session volume --stream 3 --set 1 >/dev/null 2>&1 || true
      ;;
    *)
      cmd media_session volume --stream 3 --set $((CUR_VOL - 1)) >/dev/null 2>&1 || true
      cmd media_session volume --stream 3 --set "$CUR_VOL" >/dev/null 2>&1 || true
      ;;
  esac
fi
