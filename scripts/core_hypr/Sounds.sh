#!/usr/bin/env bash
# System sound effects player
# Plays system sounds for screenshots, volume changes, and errors.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: Sounds.sh [--screenshot|--volume|--error]

set -euo pipefail

# --- Configuration ---
THEME="${SOUND_THEME:-freedesktop}"
MUTE="${SOUND_MUTE:-false}"

# --- Individual mute flags ---
MUTE_SCREENSHOTS=false
MUTE_VOLUME=false

# --- Exit if globally muted ---
[[ "$MUTE" == "true" ]] && exit 0

# --- Select sound option ---
case "${1:-}" in
    --screenshot)
        [[ "$MUTE_SCREENSHOTS" == "true" ]] && exit 0
        sound_option="screen-capture.*"
        ;;
    --volume)
        [[ "$MUTE_VOLUME" == "true" ]] && exit 0
        sound_option="audio-volume-change.*"
        ;;
    --error)
        [[ "$MUTE_SCREENSHOTS" == "true" ]] && exit 0
        sound_option="dialog-error.*"
        ;;
    *)
        echo "Usage: $0 [--screenshot|--volume|--error]"
        exit 0
        ;;
esac

# --- Resolve sound directory ---
system_dir="/usr/share/sounds"
user_dir="${HOME}/.local/share/sounds"

# NixOS compatibility
[[ -d "/run/current-system/sw/share/sounds" ]] && system_dir="/run/current-system/sw/share/sounds"

# Prefer user theme > system theme > default
if [[ -d "${user_dir}/${THEME}" ]]; then
    sound_dir="${user_dir}/${THEME}"
elif [[ -d "${system_dir}/${THEME}" ]]; then
    sound_dir="${system_dir}/${THEME}"
else
    sound_dir="${system_dir}/freedesktop"
fi

# --- Resolve inherited theme ---
inherit_theme=""
if [[ -f "${sound_dir}/index.theme" ]]; then
    inherit_theme=$(grep -i "^Inherits=" "${sound_dir}/index.theme" 2>/dev/null | cut -d= -f2 | tr -d ' ' || true)
fi

# --- Find sound file ---
find_sound() {
    local dir="$1" pattern="$2"
    find "$dir/stereo" -name "$pattern" -print -quit 2>/dev/null
}

sound_file=""
# Priority: current theme → inherited → user default → system default
[[ -n "$inherit_theme" ]] && sound_file=$(find_sound "${sound_dir}/../${inherit_theme}" "$sound_option")
[[ -z "$sound_file" ]] && sound_file=$(find_sound "$sound_dir" "$sound_option")
[[ -z "$sound_file" ]] && sound_file=$(find_sound "${user_dir}/freedesktop" "$sound_option")
[[ -z "$sound_file" ]] && sound_file=$(find_sound "${system_dir}/freedesktop" "$sound_option")

if [[ -z "$sound_file" ]] || [[ ! -f "$sound_file" ]]; then
    echo "Error: Sound file not found for $sound_option" >&2
    exit 1
fi

# --- Play sound (pipewire > pulseaudio) ---
if command -v pw-play >/dev/null 2>&1; then
    pw-play "$sound_file" 2>/dev/null
elif command -v paplay >/dev/null 2>&1; then
    paplay "$sound_file" 2>/dev/null
fi
