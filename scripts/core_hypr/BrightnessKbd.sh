#!/usr/bin/env bash
# Keyboard backlight control via brightnessctl
# Adjusts keyboard backlight with icon-based notifications.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: BrightnessKbd.sh [--get|--inc|--dec]

set -euo pipefail

# --- Configuration ---
ICON_DIR="${HOME}/.config/swaync/icons"
KBD_DEVICE="*::kbd_backlight"

# --- Get keyboard backlight level ---
get_kbd_backlight() {
    brightnessctl -d "$KBD_DEVICE" -m 2>/dev/null | cut -d, -f4 | sed 's/%//'
}

# --- Get icon based on level ---
get_icon() {
    local current
    current=$(get_kbd_backlight)
    if   (( current <= 20 )); then echo "${ICON_DIR}/brightness-20.png"
    elif (( current <= 40 )); then echo "${ICON_DIR}/brightness-40.png"
    elif (( current <= 60 )); then echo "${ICON_DIR}/brightness-60.png"
    elif (( current <= 80 )); then echo "${ICON_DIR}/brightness-80.png"
    else echo "${ICON_DIR}/brightness-100.png"
    fi
}

# --- Change keyboard backlight ---
change_kbd_backlight() {
    local step="$1" current icon
    current=$(get_kbd_backlight)
    brightnessctl -d "$KBD_DEVICE" set "$step" 2>/dev/null
    icon=$(get_icon)
    fyi --transient -t 1000 -i "$icon" "Keyboard" "Brightness: ${current}%"
}

# --- Main ---
case "${1:---help}" in
    --get)  get_kbd_backlight ;;
    --inc)  change_kbd_backlight "+30%" ;;
    --dec)  change_kbd_backlight "30%-" ;;
    *)      echo "Usage: $0 [--get|--inc|--dec]"; exit 1 ;;
esac
