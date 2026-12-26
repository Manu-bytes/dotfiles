#!/usr/bin/env bash
# Waybar layout selector
# Select and apply waybar config layout via rofi.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: WaybarLayout.sh

set -euo pipefail

# --- Configuration ---
# Core-script root: the sibling of this file's own directory (deployed
# <wm>/UserScripts -> <wm>/scripts; repo scripts/user -> scripts/core_hypr),
# then either deployed root for runs outside both layouts.
SCRIPTSDIR="${SCRIPTSDIR:-$(d="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"; for c in "$d/../scripts" "$d/../core_hypr" "$HOME/.config/sway/scripts" "$HOME/.config/hypr/scripts"; do p="$(CDPATH='' cd -- "$c" 2>/dev/null && pwd)" && [ -n "$p" ] && { printf %s "$p"; break; }; done)}"
WAYBAR_CONFIGS="${HOME}/.config/waybar/configs"
WAYBAR_CONFIG="${HOME}/.config/waybar/config"
ROFI_CONFIG="${HOME}/.config/rofi/config-waybar-layout.rasi"

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true

# --- Build menu ---
mapfile -t options < <(find "$WAYBAR_CONFIGS" -maxdepth 1 -type f -printf '%f\n' 2>/dev/null | sort)
options+=("no panel")

# --- Rofi selection ---
choice=$(printf '%s\n' "${options[@]}" | rofi -i -dmenu -config "$ROFI_CONFIG" -p "Layout:" 2>/dev/null) || exit 0
[[ -z "$choice" ]] && exit 0

# --- Apply ---
if [[ "$choice" == "no panel" ]]; then
    pidof waybar >/dev/null 2>&1 && pkill waybar 2>/dev/null || true
else
    ln -sf "${WAYBAR_CONFIGS}/${choice}" "$WAYBAR_CONFIG"
    [[ -x "${SCRIPTSDIR}/Refresh.sh" ]] && "${SCRIPTSDIR}/Refresh.sh" &
fi
