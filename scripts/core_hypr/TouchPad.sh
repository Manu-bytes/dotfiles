#!/usr/bin/env bash
# Toggle touchpad on/off
# Uses `hyprctl eval` (Lua `hl.device`) to enable/disable the touchpad device.
# NOTE: `input:touchpad:enabled` no longer exists in 0.56; per-device config
# (`device:<name>:enabled`) is required. Override detection with TOUCHPAD_NAME.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: TouchPad.sh
# Binds: Defined in keybinds.lua

set -euo pipefail

# --- Configuration ---
STATUS_FILE="${XDG_RUNTIME_DIR:-/tmp}/touchpad.status"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Resolve touchpad device name ---
get_touchpad() {
  if [[ -n "${TOUCHPAD_NAME:-}" ]]; then
    printf '%s' "$TOUCHPAD_NAME"
    return
  fi

  command -v jq >/dev/null 2>&1 || return
  hyprctl -j devices 2>/dev/null |
    jq -r '[.mice[]?, .touch[]?] | .[] | .name | select(test("touchpad|trackpad"; "i"))' 2>/dev/null |
    head -1
}

# --- Get current state ---
get_state() {
  if [[ -f "$STATUS_FILE" ]]; then
    cat "$STATUS_FILE"
  else
    echo "true"
  fi
}

# --- Apply touchpad state ---
apply_state() {
  local enabled="$1" label="$2" device
  device=$(get_touchpad)

  if [[ -z "$device" ]]; then
    notif normal "Touchpad" "No touchpad detected"
    return 1
  fi

  hyprctl eval "hl.device({ name = '$device', enabled = $enabled })" >/dev/null 2>&1
  echo "$enabled" >"$STATUS_FILE"
  notif low "Touchpad" "$label" 2500
}

# --- Toggle ---
case "$(get_state)" in
true) apply_state false "Touchpad DISABLED" ;;
false) apply_state true "Touchpad ENABLED" ;;
*) apply_state true "Touchpad ENABLED" ;;
esac
