#!/usr/bin/env bash
# GameMode toggle
# Disables animations, shadow, blur, gaps, rounding for gaming.
# Re-enables everything on second invocation. Runtime changes use `hyprctl eval`.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: GameMode.sh
# Binds: SUPER SHIFT G

set -euo pipefail

# --- Configuration ---
STATUS_FILE="${XDG_RUNTIME_DIR:-/tmp}/hypr_gamemode.status"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Get current state ---
get_state() {
  if [[ -f "$STATUS_FILE" ]]; then
    cat "$STATUS_FILE"
  else
    echo "off"
  fi
}

# --- Disable animations (gamemode on) ---
disable_effects() {
  hyprctl eval "hl.config({ animations = { enabled = false }, decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0, active_opacity = 1.0, inactive_opacity = 1.0 }, general = { gaps_in = 0, gaps_out = 0, border_size = 1 } })" >/dev/null 2>&1
  echo "on" >"$STATUS_FILE"
  notif low "GameMode" "ON — Effects disabled" 2500
}

# --- Enable animations (gamemode off) ---
enable_effects() {
  hyprctl eval "hl.config({ animations = { enabled = true }, decoration = { shadow = { enabled = true }, blur = { enabled = true, passes = 2 }, rounding = 10, active_opacity = 1.0, inactive_opacity = 0.9 }, general = { gaps_in = 5, gaps_out = 20, border_size = 2 } })" >/dev/null 2>&1
  echo "off" >"$STATUS_FILE"
  notif low "GameMode" "OFF — Effects restored" 2500
}

# --- Toggle ---
current=$(get_state)
case "$current" in
off) disable_effects ;;
on) enable_effects ;;
*) enable_effects ;;
esac
