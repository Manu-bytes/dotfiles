#!/usr/bin/env bash
# Launch/polkit authentication agent
# Starts hyprpolkitagent if not already running.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: Polkit.sh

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

# --- Launch hyprpolkitagent if not running ---
if pidof hyprpolkitagent >/dev/null 2>&1; then
  exit 0
fi

# Fallback to polkit-gnome if hyprpolkitagent is not installed
if command -v hyprpolkitagent >/dev/null 2>&1; then
  hyprpolkitagent &
elif command -v /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 >/dev/null 2>&1; then
  /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 &
else
    notif critical "Polkit" "No polkit agent found (hyprpolkitagent or polkit-gnome)"
  exit 1
fi

disown
