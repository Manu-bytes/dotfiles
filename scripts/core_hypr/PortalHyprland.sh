#!/usr/bin/env bash
# Restart xdg-desktop-portal services
# Kills and relaunches portal services for proper Wayland integration
# (file picker, screenshot, etc.).
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: PortalHyprland.sh

set -euo pipefail

# --- Kill existing portals ---
for portal in xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-wlr xdg-desktop-portal-gtk; do
  if pidof "$portal" >/dev/null 2>&1; then
    pkill "$portal" 2>/dev/null || true
  fi
done

sleep 1

# --- Relaunch ---
if command -v xdg-desktop-portal-hyprland >/dev/null 2>&1; then
  /usr/lib/xdg-desktop-portal-hyprland &
elif command -v xdg-desktop-portal-wlr >/dev/null 2>&1; then
  /usr/lib/xdg-desktop-portal-wlr &
fi

sleep 0.5
/usr/lib/xdg-desktop-portal &

disown
