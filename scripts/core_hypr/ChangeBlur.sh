#!/usr/bin/env bash
# Toggle blur on/off
# Cycles through blur pass values: off → light → heavy → off.
# Runtime changes use `hyprctl eval` (Lua); `hyprctl keyword` is obsolete in 0.56.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: ChangeBlur.sh [off|light|heavy|toggle]
# Binds: SUPER SHIFT B

set -euo pipefail

# --- Configuration ---
STATUS_FILE="${XDG_RUNTIME_DIR:-/tmp}/hypr_blur.status"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Get current blur state ---
get_state() {
  if [[ -f "$STATUS_FILE" ]]; then
    cat "$STATUS_FILE"
  else
    echo "off"
  fi
}

# --- Apply blur setting ---
apply_blur() {
  local passes="$1" label="$2"
  hyprctl eval "hl.config({ decoration = { blur = { passes = $passes } } })" >/dev/null 2>&1
  echo "$label" >"$STATUS_FILE"
  notif low "Blur" "Set to $label (passes: $passes)" 2500
}

# --- Toggle logic ---
toggle() {
  local current
  current=$(get_state)
  case "$current" in
  off) apply_blur 3 "light" ;;
  light) apply_blur 6 "heavy" ;;
  heavy) apply_blur 0 "off" ;;
  *) apply_blur 0 "off" ;;
  esac
}

# --- Main ---
case "${1:-toggle}" in
off) apply_blur 0 "off" ;;
light) apply_blur 3 "light" ;;
heavy) apply_blur 6 "heavy" ;;
toggle) toggle ;;
*)
  echo "Usage: $0 [off|light|heavy|toggle]"
  exit 1
  ;;
esac
