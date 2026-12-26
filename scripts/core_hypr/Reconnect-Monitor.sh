#!/usr/bin/env bash
# Reconnect monitor (DPMS toggle + effects)
# Turns display off/on and restores visual effects.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: Reconnect-Monitor.sh [on|off]

set -euo pipefail

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Disable visual effects ---
disable_effects() {
  hyprctl eval "hl.config({ animations = { enabled = false }, decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0, active_opacity = 1.0, inactive_opacity = 1.0 }, general = { gaps_in = 0, gaps_out = 0, border_size = 1 } })" >/dev/null 2>&1

  # Kill awww if running
  pidof awww-daemon >/dev/null 2>&1 && pkill awww-daemon 2>/dev/null || true

  notif low "Monitor" "Effects disabled" 2500
}

# --- Enable visual effects ---
enable_effects() {
  # Restart awww if not running
  if ! pidof awww-daemon >/dev/null 2>&1; then
    awww-daemon --format rgb &
    sleep 0.5
  fi

  # Restore wallpaper
  local current_wallpaper="${HOME}/.config/rofi/.current_wallpaper"
  if [[ -f "$current_wallpaper" ]]; then
    awww img "$current_wallpaper" --resize fit --filter Lanczos3 2>/dev/null &
  fi

  sleep 0.3

  # Re-run wallust, then refresh UI without generating the palette twice
  if [[ -x "${SCRIPTSDIR}/WallustSwww.sh" ]]; then
    "${SCRIPTSDIR}/WallustSwww.sh" "$current_wallpaper"
  fi
  [[ -x "${SCRIPTSDIR}/Refresh.sh" ]] && "${SCRIPTSDIR}/Refresh.sh" --skip-wallust

  notif normal "Monitor" "Effects restored" 2500
}

# --- Main ---
case "${1:-}" in
off)
  disable_effects
  hyprctl dispatch dpms off >/dev/null 2>&1
  ;;
on)
  hyprctl dispatch dpms on >/dev/null 2>&1
  sleep 1
  enable_effects
  ;;
*)
  echo "Usage: $0 [on|off]"
  exit 1
  ;;
esac
