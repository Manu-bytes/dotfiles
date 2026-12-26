#!/usr/bin/env bash
# Waybar style selector
# Select and apply waybar CSS style via rofi.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: WaybarStyles.sh

set -euo pipefail

# --- Configuration ---
# Core-script root: the sibling of this file's own directory (deployed
# <wm>/UserScripts -> <wm>/scripts; repo scripts/user -> scripts/core_hypr),
# then either deployed root for runs outside both layouts.
SCRIPTSDIR="${SCRIPTSDIR:-$(d="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"; for c in "$d/../scripts" "$d/../core_hypr" "$HOME/.config/sway/scripts" "$HOME/.config/hypr/scripts"; do p="$(CDPATH='' cd -- "$c" 2>/dev/null && pwd)" && [ -n "$p" ] && { printf %s "$p"; break; }; done)}"
WAYBAR_STYLES="${HOME}/.config/waybar/style"
WAYBAR_CSS="${HOME}/.config/waybar/style.css"
ROFI_CONFIG="${HOME}/.config/rofi/config-waybar-style.rasi"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true

# --- Build menu (strip .css extension) ---
mapfile -t options < <(find "$WAYBAR_STYLES" -maxdepth 1 -type f -name '*.css' -printf '%f\n' 2>/dev/null | sed 's/\.css$//' | sort)

if [[ ${#options[@]} -eq 0 ]]; then
    notif normal "Waybar" "No styles found in $WAYBAR_STYLES"
    exit 1
fi

# --- Rofi selection ---
choice=$(printf '%s\n' "${options[@]}" | rofi -i -dmenu -config "$ROFI_CONFIG" -p "Style:" 2>/dev/null) || exit 0
[[ -z "$choice" ]] && exit 0

# --- Apply ---
ln -sf "${WAYBAR_STYLES}/${choice}.css" "$WAYBAR_CSS"
[[ -x "${SCRIPTSDIR}/Refresh.sh" ]] && "${SCRIPTSDIR}/Refresh.sh" &
