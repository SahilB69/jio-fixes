#!/system/bin/sh
# post-fs-data.sh — runs before Zygote starts, after Magisk has mounted module files.
#
# Order of work:
#   1. boot guard (cheap, and the only thing that may disable this module)
#   2. Google provider layout fix, only when the plan enables it
#   3. boot animation restart, only when a custom animation was staged
#
# Missing plan.conf means the module must not act at all.

MODDIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -n "$MODDIR" ] || MODDIR=$(dirname "$0")
. "$MODDIR/lib/common.sh"
. "$MODDIR/lib/profile.sh"
. "$MODDIR/lib/guard.sh"

PLAN="$MODDIR/plan.conf"
if [ ! -f "$PLAN" ]; then
  jf_warn "plan.conf missing; post-fs-data doing nothing"
  exit 0
fi

if ! jf_guard_pre; then
  exit 0
fi

if [ "$(jf_plan_get "$PLAN" google_fix)" = "auto" ] && [ -f "$MODDIR/fix_mgm.sh" ]; then
  . "$MODDIR/fix_mgm.sh"
  jf_google_fix || jf_warn "google layout fix reported a conflict; see message above"
fi

if [ "$(jf_plan_get "$PLAN" boot_art)" = "atv11" ] && [ -f "$MODDIR/system/media/bootanimation.zip" ]; then
  # Magisk mounts bootanimation.zip after init has already started the service.
  setprop ctl.restart bootanim 2>/dev/null || true
fi

exit 0
