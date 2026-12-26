#!/usr/bin/env bash
# Screen brightness control via brightnessctl
# Adjusts monitor backlight with icon-based notifications.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: Brightness.sh [--get|--inc|--dec]

set -euo pipefail

# --- Configuration ---
ICON_DIR="${HOME}/.config/swaync/icons"
STEP="${BRIGHTNESS_STEP:-10}"

# --- Capability check (desktops have no backlight / brightnessctl) ---
require_backlight() {
    if ! command -v brightnessctl >/dev/null 2>&1; then
        echo "Brightness.sh: brightnessctl not installed; no backlight to control." >&2
        exit 1
    fi
    if [[ ! -d /sys/class/backlight ]] || [[ -z "$(ls -A /sys/class/backlight 2>/dev/null)" ]]; then
        echo "Brightness.sh: no backlight device found; nothing to control." >&2
        exit 1
    fi
}

# --- Get current brightness ---
get_backlight() {
    brightnessctl -m 2>/dev/null | cut -d, -f4 | sed 's/%//'
}

# --- Get icon based on brightness level ---
get_icon() {
    local current
    current=$(get_backlight)
    if   (( current <= 20 )); then echo "${ICON_DIR}/brightness-20.png"
    elif (( current <= 40 )); then echo "${ICON_DIR}/brightness-40.png"
    elif (( current <= 60 )); then echo "${ICON_DIR}/brightness-60.png"
    elif (( current <= 80 )); then echo "${ICON_DIR}/brightness-80.png"
    else echo "${ICON_DIR}/brightness-100.png"
    fi
}

# --- Change brightness ---
change_backlight() {
    local direction="$1" current new_brightness icon

    current=$(get_backlight)

    if [[ "$direction" == "inc" ]]; then
        new_brightness=$(( current + STEP ))
    else
        new_brightness=$(( current - STEP ))
    fi

    # Clamp to valid range
    (( new_brightness < 5 )) && new_brightness=5
    (( new_brightness > 100 )) && new_brightness=100

    brightnessctl set "${new_brightness}%" 2>/dev/null
    icon=$(get_icon)
    # SWAYNC_NO_SCRIPT keeps swaync from layering its notification-sound hook
    # (fallback beep) over this transient OSD.
    fyi --transient -H boolean:SWAYNC_NO_SCRIPT:true -t 1000 -i "$icon" "Screen" "Brightness: ${new_brightness}%" 2>/dev/null || true
}

# --- Main ---
case "${1:---help}" in
    --get)  require_backlight; get_backlight ;;
    --inc)  require_backlight; change_backlight "inc" ;;
    --dec)  require_backlight; change_backlight "dec" ;;
    *)      echo "Usage: $0 [--get|--inc|--dec]"; exit 1 ;;
esac
