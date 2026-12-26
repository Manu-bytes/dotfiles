#!/usr/bin/env bash
# Set random wallpaper from ~/Pictures/wallpapers
# Picks a random image and applies it via awww + wallust.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: WallpaperRandom.sh
# Binds: CTRL ALT W

set -euo pipefail

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
WALL_DIR="${HOME}/Pictures/wallpapers"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Get focused monitor (sway via SWAYSOCK, Hyprland fallback) ---
focused_monitor=$("$HOME/.local/lib/wl-focused-output" 2>/dev/null ||
  hyprctl monitors 2>/dev/null | awk '/^Monitor/{name=$2} /focused: yes/{print name}')

# --- Find random wallpaper ---
random_wall=$(find "$WALL_DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' \) -print0 2>/dev/null | shuf -z -n 1)

if [[ -z "$random_wall" ]]; then
    notif normal "Wallpaper" "No wallpapers found in $WALL_DIR"
  exit 1
fi

# --- Init awww if not running ---
awww query >/dev/null 2>&1 || awww-daemon --format rgb &

# --- Apply wallpaper ---
awww img -o "$focused_monitor" "$random_wall" \
  --transition-fps 30 --transition-type random --transition-duration 1 \
  --transition-bezier ".43,1.19,1,.4" --resize fit --filter Lanczos3 2>/dev/null

# --- Run wallust, then refresh UI (palette already generated) ---
if [[ -x "${SCRIPTSDIR}/WallustSwww.sh" ]]; then
  "${SCRIPTSDIR}/WallustSwww.sh" "$random_wall"
fi
[[ -x "${SCRIPTSDIR}/Refresh.sh" ]] && "${SCRIPTSDIR}/Refresh.sh" --skip-wallust
