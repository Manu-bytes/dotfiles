#!/usr/bin/env bash
# Kill active window's process
# Kills the process owning the currently focused Hyprland window.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: KillActiveProcess.sh [--force]
# Binds: Defined in keybinds.lua

set -euo pipefail

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Get active window PID ---
active_pid=$(hyprctl -j activewindow 2>/dev/null | jq -r '.pid // empty')

if [[ -z "$active_pid" ]] || [[ "$active_pid" == "null" ]]; then
    notif normal "Kill" "No active window"
  exit 1
fi

# --- Validate PID exists ---
if ! kill -0 "$active_pid" 2>/dev/null; then
    notif normal "Kill" "Process $active_pid not found"
  exit 1
fi

# --- Get window class for notification ---
window_class=$(hyprctl -j activewindow 2>/dev/null | jq -r '.class // "unknown"')

# --- Kill process ---
if [[ "${1:-}" == "--force" ]]; then
  kill -9 "$active_pid" 2>/dev/null
else
  kill "$active_pid" 2>/dev/null
fi

if [[ $? -eq 0 ]]; then
    notif low "Kill" "Killed $window_class (PID: $active_pid)" 2500
else
    notif normal "Kill" "Failed to kill $window_class"
  exit 1
fi
