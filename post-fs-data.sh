#!/system/bin/sh
MODDIR=${0%/*}

# Fix MGM module layout before Magisk magic_mount in case MGM was installed after jio-fixes
if [ -f "$MODDIR/fix_mgm.sh" ]; then
  . "$MODDIR/fix_mgm.sh"
  [ "${MGM_CHANGED:-0}" = "1" ] && rm -rf /data/system/package_cache/*
fi

# Disable Jio's proprietary boot video and restart bootanim so bootanimation.zip plays
setprop persist.vendor.media.bootvideo 0
setprop persist.sys.bootvideo 0
setprop ctl.restart bootanim
