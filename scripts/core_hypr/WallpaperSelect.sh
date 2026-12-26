#!/usr/bin/env bash
# Wallpaper selector with rofi preview
# Displays wallpapers in rofi with icon previews and applies selection via awww.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: WallpaperSelect.sh
# Binds: SUPER Q

set -euo pipefail

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
WALL_DIR="${HOME}/Pictures/wallpapers"
ROFI_CONFIG="${HOME}/.config/rofi/config-wallpaper.rasi"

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

# --- awww transition params ---
AWWW_PARAMS="--transition-fps 60 --transition-type any --transition-duration 2 --resize fit --filter Lanczos3"

# --- Kill swaybg if running ---
pidof swaybg >/dev/null 2>&1 && pkill swaybg 2>/dev/null || true

# --- Init awww if not running ---
awww query >/dev/null 2>&1 || awww-daemon --format rgb &

# --- Collect wallpapers ---
mapfile -d '' PICS < <(find "$WALL_DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' \) -print0 2>/dev/null | sort -z)

if [[ ${#PICS[@]} -eq 0 ]]; then
    notif normal "Wallpaper" "No wallpapers found in $WALL_DIR"
  exit 1
fi

# --- Random wallpaper (first entry) ---
RANDOM_PIC="${PICS[$((RANDOM % ${#PICS[@]}))]}"
RANDOM_LABEL=". random"

# --- Build rofi menu with icons ---
menu() {
  printf "%s\x00icon\x1f%s\n" "$RANDOM_LABEL" "$RANDOM_PIC"
  for pic_path in "${PICS[@]}"; do
    pic_name=$(basename "$pic_path")
    if [[ ! "$pic_name" =~ \.gif$ ]]; then
      printf "%s\x00icon\x1f%s\n" "${pic_name%.*}" "$pic_path"
    else
      printf "%s\n" "$pic_name"
    fi
  done
}

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi || true

# --- Rofi selection ---
choice=$(menu | rofi -i -show -dmenu -config "$ROFI_CONFIG" 2>/dev/null) || exit 0
choice=$(echo "$choice" | xargs) # trim whitespace

if [[ -z "$choice" ]]; then
  exit 0
fi

# --- Apply selection ---
selected_pic=""
if [[ "$choice" == "$RANDOM_LABEL" ]]; then
  selected_pic="$RANDOM_PIC"
  awww img -o "$focused_monitor" "$selected_pic" $AWWW_PARAMS 2>/dev/null
else
  # Find matching file
  found=false
  for pic_path in "${PICS[@]}"; do
    pic_name=$(basename "$pic_path")
    if [[ "$pic_name" == "$choice"* ]]; then
      selected_pic="$pic_path"
      awww img -o "$focused_monitor" "$selected_pic" $AWWW_PARAMS 2>/dev/null
      found=true
      break
    fi
  done
  if ! $found; then
        notif normal "Wallpaper" "Image not found: $choice"
    exit 1
  fi
fi

# --- Refresh theme ---
# Foreground: the selected path is explicit, so there is no need to wait for
# the awww cache. Refresh must not generate the palette a second time.
if [[ -x "${SCRIPTSDIR}/WallustSwww.sh" ]]; then
  "${SCRIPTSDIR}/WallustSwww.sh" "$selected_pic"
fi
[[ -x "${SCRIPTSDIR}/Refresh.sh" ]] && "${SCRIPTSDIR}/Refresh.sh" --skip-wallust
