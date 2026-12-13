#!/system/bin/sh
# Shared helpers. POSIX sh / mksh only: no local, no arrays, no [[ ]].
# Every external command is overridable so the test-suite can run on a host.

JF_TAG="jio-fixes"
JF_DATA_DIR=${JF_DATA_DIR:-/data/adb/jio-fixes}
JF_STATE_DIR="$JF_DATA_DIR/state"
JF_JOURNAL=${JF_JOURNAL:-$JF_STATE_DIR/journal.tsv}
JF_CONFIG=${JF_CONFIG:-$JF_DATA_DIR/config.conf}

jf_note() {
  if command -v ui_print >/dev/null 2>&1; then
    ui_print "$*"
  else
    printf '%s\n' "$*"
  fi
  ${JF_LOG:-log} -t "$JF_TAG" "$*" 2>/dev/null || true
}

# Warnings/errors go to stderr: callers capture stdout (e.g. PLAN=$(jf_resolve ...)).
jf_warn() {
  jf_note "! $*" >&2
}
jf_err() {
  jf_note "! ERROR: $*" >&2
}

jf_die() {
  jf_err "$*"
  if command -v abort >/dev/null 2>&1; then abort "! $*"; fi
  exit 1
}

jf_getprop() { ${JF_GETPROP:-getprop} "$1" 2>/dev/null | tr -d '\r'; }
jf_settings() { ${JF_SETTINGS:-settings} "$@" 2>/dev/null; }
jf_pm() { ${JF_PM:-pm} "$@" 2>/dev/null; }
jf_cmd() { ${JF_CMD:-cmd} "$@" 2>/dev/null; }
jf_dumpsys() { ${JF_DUMPSYS:-dumpsys} "$@" 2>/dev/null; }

# All sysfs/procfs access goes through JF_SYSFS so tests can substitute a tree.
jf_syspath() { printf '%s%s' "${JF_SYSFS:-}" "$1"; }
jf_rd() { cat "$(jf_syspath "$1")" 2>/dev/null | tr -d '\r\n'; }
jf_wr() { printf '%s\n' "$2" > "$(jf_syspath "$1")" 2>/dev/null; }
jf_exists() { [ -e "$(jf_syspath "$1")" ]; }

jf_trim() {
  printf '%s' "$1" | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

jf_truthy() {
  case "$1" in on|1|yes|true|auto) return 0 ;; *) return 1 ;; esac
}

# Package provider: system | updated | user | absent
jf_pkg_provider() {
  _pkg=$1
  _path=$(jf_pm path "$_pkg" | head -n 1 | tr -d '\r')
  case "$_path" in
    "") printf 'absent\n' ;;
    package:/data/app/*)
      if jf_dumpsys package "$_pkg" | grep -q 'UPDATED_SYSTEM_APP'; then
        printf 'updated\n'
      else
        printf 'user\n'
      fi
      ;;
    package:*) printf 'system\n' ;;
    *) printf 'absent\n' ;;
  esac
}

jf_mkdirs() { mkdir -p "$1" 2>/dev/null || true; }

# ---- settings journal ------------------------------------------------------
# One record per owned key, written before the first mutation:
#   settings<TAB>namespace<TAB>key<TAB>original-or-__ABSENT__<TAB>applied
# Restore only reverts keys that still hold the value this module applied.

jf_journal_init() {
  jf_mkdirs "$JF_STATE_DIR"
  [ -f "$JF_JOURNAL" ] || : > "$JF_JOURNAL"
}

jf_journal_has() {
  [ -f "$JF_JOURNAL" ] || return 1
  awk -F'\t' -v ns="$1" -v k="$2" '$1=="settings" && $2==ns && $3==k {found=1} END{exit !found}' "$JF_JOURNAL"
}

jf_journal_add() {
  jf_mkdirs "$JF_STATE_DIR"
  printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5" >> "$JF_JOURNAL"
}

# jf_set <namespace> <key> <desired>
jf_set() {
  _ns=$1; _key=$2; _want=$3
  _cur=$(jf_settings get "$_ns" "$_key" | tr -d '\r')
  _curv=${_cur:-__ABSENT__}
  [ "$_curv" = "null" ] && _curv=__ABSENT__
  if [ "$_curv" = "$_want" ]; then return 0; fi
  jf_journal_init
  if ! jf_journal_has "$_ns" "$_key"; then
    jf_journal_add settings "$_ns" "$_key" "$_curv" "$_want"
  fi
  jf_settings put "$_ns" "$_key" "$_want"
  _now=$(jf_settings get "$_ns" "$_key" | tr -d '\r')
  if [ "$_now" = "$_want" ]; then
    return 0
  fi
  jf_warn "setting $_ns/$_key did not take effect (wanted $_want, got ${_now:-empty})"
  return 1
}

# jf_set_pkg_state <package> <enabled|disabled>
jf_set_pkg_state() {
  _pkg=$1; _state=$2
  _cur=$(jf_pm list packages -d | tr -d '\r' | grep -cx "package:$_pkg")
  case "$_state" in
    disabled) [ "$_cur" = "1" ] && return 0 ;;
    enabled) [ "$_cur" = "1" ] || return 0 ;;
  esac
  jf_journal_init
  _have=$(awk -F'\t' -v p="$_pkg" '$1=="pkg" && $2==p {found=1} END{print found?"1":"0"}' "$JF_JOURNAL")
  if [ "$_have" = "0" ]; then
    if [ "$_cur" = "1" ]; then _orig=disabled; else _orig=enabled; fi
    jf_journal_add pkg "$_pkg" "-" "$_orig" "$_state"
  fi
  case "$_state" in
    disabled) jf_pm disable-user --user 0 "$_pkg" >/dev/null ;;
    enabled) jf_pm enable "$_pkg" >/dev/null ;;
  esac
}
