#!/system/bin/sh
MODDIR=${0%/*}

# Fix MGM module layout before Magisk magic_mount in case MGM was installed after jio-fixes
if [ -f "$MODDIR/fix_mgm.sh" ]; then
  . "$MODDIR/fix_mgm.sh"
  [ "${MGM_CHANGED:-0}" = "1" ] && rm -rf /data/system/package_cache/*
fi

# Restart bootanim so Magisk-mounted bootanimation.zip plays (bootvideo props live in system.prop)
setprop ctl.restart bootanim
