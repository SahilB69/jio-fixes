#!/system/bin/sh
# Runs when Magisk removes the module. Android services are not guaranteed here,
# so this only reports and preserves state; it never forces package settings.
#
# Persistent settings changed by the module are restored with the journal, which
# must be applied while the system is up, BEFORE removing the module:
#
#   sh /data/adb/jio-fixes/restore/jio-fixes restore --dry-run
#   sh /data/adb/jio-fixes/restore/jio-fixes restore
#
# The restore kit is copied to /data/adb/jio-fixes/restore at install time so it
# survives module removal.

. "${0%/*}/lib/common.sh" 2>/dev/null || true

if [ -f "$JF_STATE_DIR/journal.tsv" ] && [ -s "$JF_STATE_DIR/journal.tsv" ]; then
  echo "jio-fixes removed. Journal preserved at $JF_STATE_DIR/journal.tsv"
  echo "To revert settings changed by this module, reboot first, then run:"
  echo "  sh /data/adb/jio-fixes/restore/jio-fixes status"
  echo "  sh /data/adb/jio-fixes/restore/jio-fixes restore --dry-run"
  echo "  sh /data/adb/jio-fixes/restore/jio-fixes restore"
else
  echo "jio-fixes removed. No persistent settings were journaled."
fi
exit 0
