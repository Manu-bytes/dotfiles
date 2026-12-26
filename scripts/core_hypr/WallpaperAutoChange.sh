#!/usr/bin/env bash
# Auto-rotate wallpaper from directory
# Randomly cycles through wallpapers at set intervals using awww.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: WallpaperAutoChange.sh <directory>

set -euo pipefail

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
INTERVAL="${WALLPAPER_INTERVAL:-1800}" # seconds between changes

# --- Validate arguments ---
if [[ $# -lt 1 ]] || [[ ! -d "$1" ]]; then
  echo "Usage: $0 <directory containing images>"
  exit 1
fi

WALL_DIR="$1"

# --- Get focused monitor (sway via SWAYSOCK, Hyprland fallback) ---
focused_monitor=$("$HOME/.local/lib/wl-focused-output" 2>/dev/null ||
  hyprctl monitors 2>/dev/null | awk '/^Monitor/{name=$2} /focused: yes/{print name}')

# --- awww transition config ---
export AWWW_TRANSITION_FPS=60
export AWWW_TRANSITION=simple

# --- Infinite loop: shuffle wallpapers ---
while true; do
  find "$WALL_DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' \) -print0 2>/dev/null |
    shuf -z | while IFS= read -r -d '' img; do
    awww img -o "$focused_monitor" "$img" --resize fit --filter Lanczos3 2>/dev/null
    [[ -x "${SCRIPTSDIR}/RefreshNoWaybar.sh" ]] && "${SCRIPTSDIR}/RefreshNoWaybar.sh" &
    sleep "$INTERVAL"
  done
done
