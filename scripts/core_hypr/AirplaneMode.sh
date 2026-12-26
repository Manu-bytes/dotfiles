#!/usr/bin/env bash
# Airplane mode toggle via rfkill
# Toggles all wireless devices on/off using rfkill.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: AirplaneMode.sh

set -euo pipefail

# --- Configuration ---
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Check current state ---
if rfkill list wifi 2>/dev/null | grep -q "Soft blocked: yes"; then
    rfkill unblock wifi 2>/dev/null
    notif low "Airplane" "Mode: OFF" 2500
else
    rfkill block wifi 2>/dev/null
    notif low "Airplane" "Mode: ON" 2500
fi
