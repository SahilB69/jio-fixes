#!/system/bin/sh
# Module-scoped boot guard. Counts boots that never reached a healthy service.sh
# acknowledgment and disables only this module, once, after three attempts.
# It never reboots the device and never touches other modules.

jf_guard_pre() {
  _gdir="$JF_STATE_DIR"
  jf_mkdirs "$_gdir"
  _id=$(cat /proc/sys/kernel/random/boot_id 2>/dev/null | tr -d '\r\n')
  _last=$(cat "$_gdir/boot.last" 2>/dev/null | tr -d '\r\n')
  _count=$(cat "$_gdir/boot.count" 2>/dev/null | tr -d '\r\n')
  case "$_count" in ''|*[!0-9]*) _count=0 ;; esac

  if [ -n "$_id" ] && [ "$_id" = "$_last" ]; then
    jf_note "boot guard: same boot session, counter unchanged ($_count)"
    return 0
  fi

  _count=$((_count + 1))
  printf '%s\n' "$_count" > "$_gdir/boot.count" 2>/dev/null || true
  [ -n "$_id" ] && printf '%s\n' "$_id" > "$_gdir/boot.last" 2>/dev/null || true

  if [ "$_count" -gt 3 ]; then
    touch "$MODDIR/disable" 2>/dev/null || true
    printf 'disabled_after=%s\n' "$_count" >> "$_gdir/guard.log" 2>/dev/null || true
    jf_warn "boot guard: 3 boots without a healthy start; disabling jio-fixes for the next boot"
    jf_warn "re-enable in Magisk after checking logs, or run: magisk --remove-modules"
    return 1
  fi

  jf_note "boot guard: attempt $_count of 3"
  return 0
}

jf_guard_ack() {
  jf_mkdirs "$JF_STATE_DIR"
  : > "$JF_STATE_DIR/boot.count" 2>/dev/null || true
  date +%s > "$JF_STATE_DIR/boot.acked" 2>/dev/null || true
}

jf_guard_state() {
  _c=$(cat "$JF_STATE_DIR/boot.count" 2>/dev/null | tr -d '\r\n')
  _a=$(cat "$JF_STATE_DIR/boot.acked" 2>/dev/null | tr -d '\r\n')
  printf 'pending_boots=%s\nlast_healthy=%s\n' "${_c:-0}" "${_a:-never}"
}
