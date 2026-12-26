#!/usr/bin/env bash
# Cycle Hyprland layout (dwindle ↔ master)
# Uses `hyprctl eval` (Lua `hl.config`) to swap the layout at runtime.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: ChangeLayout.sh
# Binds: SUPER ALT L

set -euo pipefail

# --- Configuration ---
STATUS_FILE="${XDG_RUNTIME_DIR:-/tmp}/hypr_layout.status"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Get current layout ---
get_state() {
  if [[ -f "$STATUS_FILE" ]]; then
    cat "$STATUS_FILE"
  else
    echo "dwindle"
  fi
}

# --- Cycle layout ---
current=$(get_state)
case "$current" in
dwindle)
  hyprctl eval 'hl.config({ general = { layout = "master" } })' >/dev/null 2>&1
  echo "master" >"$STATUS_FILE"
  notif low "Layout" "Switched to Master" 2000
  ;;
master)
  hyprctl eval 'hl.config({ general = { layout = "dwindle" } })' >/dev/null 2>&1
  echo "dwindle" >"$STATUS_FILE"
  notif low "Layout" "Switched to Dwindle" 2000
  ;;
*)
  hyprctl eval 'hl.config({ general = { layout = "dwindle" } })' >/dev/null 2>&1
  echo "dwindle" >"$STATUS_FILE"
  notif low "Layout" "Switched to Dwindle" 2000
  ;;
esac
