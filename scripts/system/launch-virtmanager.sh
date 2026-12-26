#!/usr/bin/env bash
# Virtual Machine Manager launcher
# Starts libvirtd if not running (requires polkit), then launches virt-manager.
#
# Usage: launch-virtmanager.sh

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

if ! systemctl is-active --quiet libvirtd.service; then
  pkexec systemctl start libvirtd.service || {
    notif critical "Error" "Failed to start libvirtd"
    exit 1
  }
fi

exec virt-manager
