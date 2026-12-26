#!/usr/bin/env bash
# Oh-My-Zsh theme switcher
# Select and apply OMZ themes via rofi with live preview.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: ZshChangeTheme.sh

set -euo pipefail

# --- Configuration ---
THEMES_DIR="${HOME}/.oh-my-zsh/themes"
ZSH_RC="${HOME}/.zshrc"
ROFI_CONFIG="${HOME}/.config/rofi/config-zsh-theme.rasi"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Build themes list ---
if [[ ! -d "$THEMES_DIR" ]]; then
    notif critical "Error" "Themes directory not found: $THEMES_DIR"
    exit 1
fi

mapfile -t themes < <(find "$THEMES_DIR" -type f -name '*.zsh-theme' -printf '%f\n' 2>/dev/null | sed 's/\.zsh-theme$//' | sort)
themes=("Random" "${themes[@]}")

if [[ ${#themes[@]} -le 1 ]]; then
    notif critical "Error" "No themes found"
    exit 1
fi

# --- Rofi selection ---
choice=$(printf '%s\n' "${themes[@]}" | rofi -i -dmenu -config "$ROFI_CONFIG" -p "Theme:" 2>/dev/null) || exit 0

if [[ -z "$choice" ]]; then
    notif low "Info" "No theme selected" 2000
    exit 0
fi

# --- Resolve theme ---
if [[ "$choice" == "Random" ]]; then
    random_idx=$(( RANDOM % (${#themes[@]} - 1) + 1 ))
    theme_to_set="${themes[$random_idx]}"
    notif low "Random theme:" "Selected: $theme_to_set" 2500
else
    theme_to_set="$choice"
    notif low "Theme selected:" "$choice" 2500
fi

# --- Apply to .zshrc ---
if [[ -f "$ZSH_RC" ]]; then
    sed -i "s/^ZSH_THEME=.*/ZSH_THEME=\"${theme_to_set}\"/" "$ZSH_RC"
    notif low "OMZ theme" "Applied. Restart your terminal." 3000
else
    notif critical "Error" "~/.zshrc not found"
    exit 1
fi
