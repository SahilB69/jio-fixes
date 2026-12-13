#!/system/bin/sh
# Device identity, profile matching, config validation and plan resolution.
# No eval/source of user data: config files are parsed as key=value data only.

JF_PROFILE_DIR=${JF_PROFILE_DIR:-$(dirname "${0:-/}")/profiles}

JF_KEYS="home youtube debloat telemetry_block boot_art boot_video_mute wake_chime keylayout cpu zram animations cec inactivity assistant provisioning adb_keepalive google_fix bt_audio bt_toggle"

# --- identity -------------------------------------------------------------
jf_identity() {
  printf '%s|%s|%s|%s|%s\n' \
    "$(jf_trim "$(jf_getprop ro.product.model)")" \
    "$(jf_trim "$(jf_getprop ro.build.display.id)")" \
    "$(jf_trim "$(jf_getprop ro.build.version.sdk)")" \
    "$(jf_trim "$(jf_getprop ro.product.cpu.abi)")" \
    "$(jf_trim "$(jf_getprop ro.product.device)")"
}

jf_identity_lines() {
  _id=$(jf_identity)
  printf 'model=%s\ndisplay=%s\nsdk=%s\nabi=%s\ndevice=%s\n' \
    "$(printf '%s' "$_id" | cut -d'|' -f1)" \
    "$(printf '%s' "$_id" | cut -d'|' -f2)" \
    "$(printf '%s' "$_id" | cut -d'|' -f3)" \
    "$(printf '%s' "$_id" | cut -d'|' -f4)" \
    "$(printf '%s' "$_id" | cut -d'|' -f5)"
}

# Reads a scalar from a profile/plan file. Missing key prints nothing.
jf_conf_get() {
  [ -f "$1" ] || return 0
  awk -v k="$2" '
    /^[[:space:]]*#/ { next }
    {
      i = index($0, "=")
      if (i == 0) next
      key = substr($0, 1, i - 1)
      val = substr($0, i + 1)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", key)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", val)
      if (key == k) { print val; exit }
    }' "$1"
}

# --- profiles -------------------------------------------------------------
# Every declared tuple field must be present and match exactly. `display_prefix`
# exists only for the original target whose exact build id is still unconfirmed;
# it never matches a different model. A partial or contradictory identity never matches.
jf_match_profile() {
  _model=$(jf_getprop ro.product.model | tr -d '\r')
  _display=$(jf_getprop ro.build.display.id | tr -d '\r')
  _sdk=$(jf_getprop ro.build.version.sdk | tr -d '\r')
  _abi=$(jf_getprop ro.product.cpu.abi | tr -d '\r')
  _model=$(jf_trim "$_model"); _display=$(jf_trim "$_display")
  _sdk=$(jf_trim "$_sdk"); _abi=$(jf_trim "$_abi")

  for _conf in "$JF_PROFILE_DIR"/*.conf; do
    [ -f "$_conf" ] || continue
    _pmodel=$(jf_conf_get "$_conf" model)
    _pdisplay=$(jf_conf_get "$_conf" display)
    _psdk=$(jf_conf_get "$_conf" sdk)
    _pabi=$(jf_conf_get "$_conf" abi)
    _pdisp_prefix=$(jf_conf_get "$_conf" display_prefix)
    [ -n "$_pmodel" ] && [ -n "$_psdk" ] && [ -n "$_pabi" ] || continue
    [ -n "$_pdisplay" ] || [ -n "$_pdisp_prefix" ] || continue
    if [ -n "$_pdisplay" ]; then
      [ "$_display" = "$_pdisplay" ] || continue
    else
      # prefix match must not swallow a longer version such as 23.1.110
      case "$_display" in
        "$_pdisp_prefix"*) ;;
        *) continue ;;
      esac
      _rest=${_display#"$_pdisp_prefix"}
      case "$_rest" in
        [0-9]*) continue ;;
      esac
    fi
    [ "$_model" = "$_pmodel" ] && [ "$_sdk" = "$_psdk" ] && [ "$_abi" = "$_pabi" ] || continue
    printf '%s\n' "$_conf"
    return 0
  done
  return 1
}

jf_unsupported_reason() {
  _m=$(jf_trim "$(jf_getprop ro.product.model)")
  _d=$(jf_trim "$(jf_getprop ro.build.display.id)")
  _s=$(jf_trim "$(jf_getprop ro.build.version.sdk)")
  _a=$(jf_trim "$(jf_getprop ro.product.cpu.abi)")
  if [ -z "$_m" ] || [ -z "$_d" ] || [ -z "$_s" ] || [ -z "$_a" ]; then
    printf 'device identity is incomplete (model=%s display=%s sdk=%s abi=%s)\n' \
      "${_m:-<empty>}" "${_d:-<empty>}" "${_s:-<empty>}" "${_a:-<empty>}"
  else
    printf 'no exact profile for model=%s display=%s sdk=%s abi=%s\n' "$_m" "$_d" "$_s" "$_a"
  fi
}

# --- config validation ----------------------------------------------------
jf_key_allowed() {
  case "$1" in
    home|youtube|debloat|telemetry_block|boot_art|boot_video_mute|wake_chime) return 0 ;;
    keylayout|cpu|zram|animations|cec|inactivity|assistant) return 0 ;;
    provisioning|adb_keepalive|google_fix|bt_audio|bt_toggle) return 0 ;;
  esac
  return 1
}

jf_value_allowed() {
  case "$1" in
    home) case "$2" in keep|talkies|stock) return 0 ;; esac ;;
    youtube) case "$2" in auto|preserve|bridge) return 0 ;; esac ;;
    debloat) case "$2" in none|legacy|custom) return 0 ;; esac ;;
    debloat_custom)
      _bad=$(printf '%s' "$2" | tr -d 'A-Za-z0-9_. ')
      [ -z "$_bad" ] && return 0
      ;;
    telemetry_block) case "$2" in on|off) return 0 ;; esac ;;
    boot_art) case "$2" in stock|atv11) return 0 ;; esac ;;
    boot_video_mute|wake_chime|adb_keepalive|bt_toggle) case "$2" in on|off) return 0 ;; esac ;;
    keylayout) case "$2" in vendor|none) return 0 ;; esac ;;
    cpu) case "$2" in stock|schedutil_500) return 0 ;; esac ;;
    zram) case "$2" in stock|lz4_768) return 0 ;; esac ;;
    animations) case "$2" in stock|0.5) return 0 ;; esac ;;
    cec) case "$2" in stock|on) return 0 ;; esac ;;
    inactivity) case "$2" in keep|off) return 0 ;; esac ;;
    assistant) case "$2" in keep|katniss) return 0 ;; esac ;;
    provisioning) case "$2" in keep|on) return 0 ;; esac ;;
    google_fix) case "$2" in auto|off) return 0 ;; esac ;;
    bt_audio) case "$2" in off|auto) return 0 ;; esac ;;
  esac
  return 1
}

# Validates a config file; prints accepted key=value lines plus debloat_custom.
# Returns 1 (and explains) if the file contains anything unsafe or unknown.
jf_config_parse() {
  _file=$1
  [ -f "$_file" ] || return 0
  _rc=0
  _seen=""
  _n=0
  while IFS= read -r _line || [ -n "$_line" ]; do
    _n=$((_n + 1))
    _line=$(printf '%s' "$_line" | tr -d '\r')
    case "$_line" in
      ''|'#'*) continue ;;
    esac
    case "$_line" in
      *=*) ;;
      *) jf_warn "config line $_n ignored: not key=value" >&2; _rc=1; continue ;;
    esac
    _k=$(jf_trim "${_line%%=*}")
    _v=$(jf_trim "${_line#*=}")
    case "$_k" in
      debloat_custom) : ;;
      *) if ! jf_key_allowed "$_k"; then jf_warn "config line $_n ignored: unknown key '$_k'" >&2; _rc=1; continue; fi ;;
    esac
    if ! jf_value_allowed "$_k" "$_v"; then
      jf_warn "config line $_n ignored: invalid value for '$_k'" >&2; _rc=1; continue
    fi
    case " $_seen " in
      *" $_k "*) jf_warn "config line $_n ignored: duplicate key '$_k'" >&2; _rc=1; continue ;;
    esac
    _seen="$_seen $_k"
    printf '%s=%s\n' "$_k" "$_v"
  done < "$_file"
  return $_rc
}

# --- resolution -----------------------------------------------------------
# Prints the resolved plan. caps.<key> lists the values a profile supports;
# an unsupported request falls back to the profile default and is reported.
jf_resolve() {
  _conf=$1
  _id=$(jf_conf_get "$_conf" id)
  _fw=$(jf_conf_get "$_conf" fw)

  _cfg=""
  _cfg_ok=0
  if [ -f "$JF_CONFIG" ]; then
    _parsed=$(jf_config_parse "$JF_CONFIG")
    if [ $? -eq 0 ]; then
      _cfg=$_parsed
      _cfg_ok=1
    else
      jf_warn "config $JF_CONFIG rejected; using profile defaults"
      _cfg=""
    fi
  fi

  printf 'profile=%s\n' "${_id:-unknown}"
  printf 'fw=%s\n' "$_fw"
  printf 'install_fw=%s\n' "$([ -n "$_fw" ] && echo 1 || echo 0)"
  printf 'config_ok=%s\n' "$_cfg_ok"

  for _k in $JF_KEYS; do
    _v=""
    if [ -n "$_cfg" ]; then
      _v=$(printf '%s\n' "$_cfg" | awk -v k="$_k" -F= '$1==k {print substr($0, length(k)+2); exit}')
    fi
    if [ -z "$_v" ]; then
      _v=$(jf_conf_get "$_conf" "default.$_k")
    fi
    [ -n "$_v" ] || _v=keep

    _cap=$(jf_conf_get "$_conf" "caps.$_k")
    if [ -n "$_cap" ] && ! printf ' %s ' "$_cap" | grep -q " $_v "; then
      _def=$(jf_conf_get "$_conf" "default.$_k")
      jf_warn "'$_k=$_v' is not supported on this profile; using '${_def:-keep}'"
      _v=${_def:-keep}
    fi
    printf '%s=%s\n' "$_k" "$_v"
  done

  # custom debloat list is passed through verbatim (validated against the
  # staged allowlist by customize.sh, which is the only place it can be read).
  _custom=""
  if [ -n "$_cfg" ]; then
    _custom=$(printf '%s\n' "$_cfg" | awk -F= '$1=="debloat_custom" {print substr($0, length("debloat_custom=") + 1); exit}')
  fi
  printf 'debloat_custom=%s\n' "$_custom"
  printf 'payload=%s\n' "${JF_PAYLOAD:-}"
}

jf_plan_get() {
  jf_conf_get "$1" "$2"
}
