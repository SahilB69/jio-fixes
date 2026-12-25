#!/system/bin/sh
MODDIR=${0%/*}

# Fix MGM module layout before Magisk magic_mount in case MGM was installed after jio-fixes
if [ -f "$MODDIR/fix_mgm.sh" ]; then
  . "$MODDIR/fix_mgm.sh"
  [ "${MGM_CHANGED:-0}" = "1" ] && rm -rf /data/system/package_cache/*
fi

# Allow Amlogic audio HAL to stat/read HDMI audio capabilities on hotplug
if command -v magiskpolicy >/dev/null 2>&1; then
  magiskpolicy --live "allow hal_audio_default sysfs_audio_cap file { getattr read open }" 2>/dev/null || true
fi

# Restart bootanim so Magisk-mounted bootanimation.zip plays (bootvideo props live in system.prop)
setprop ctl.restart bootanim
