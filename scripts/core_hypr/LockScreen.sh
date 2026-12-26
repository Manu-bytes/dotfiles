#!/usr/bin/env bash
# Launch the session locker (idempotent)
# Prevents duplicate locker instances. Designed for waybar/swaync triggers.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: LockScreen.sh
# Binds: CTRL ALT L (waybar/swaync)

set -euo pipefail

if [[ -n "${SWAYSOCK:-}" ]]; then
  # --- Launch swaylock if not already running (sway session) ---
  if pidof swaylock >/dev/null 2>&1; then
    exit 0
  fi

  swaylock -f &
  disown
else
  # --- Launch hyprlock if not already running (Hyprland session) ---
  if pidof hyprlock >/dev/null 2>&1; then
    exit 0
  fi

  hyprlock -q &
  disown
fi
