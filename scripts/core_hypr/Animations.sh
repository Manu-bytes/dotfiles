#!/usr/bin/env bash
# Animations preset selector
# Applies Hyprland 0.56 animation presets in real-time via `hyprctl eval`
# (Lua `hl.animation({ ... })` statements). Original concept: JaKooLit.
#
# Presets live in $HOME/.config/hypr/animations/*.lua (or .conf), one Lua
# statement per line. `hyprctl keyword` is obsolete under the Lua config system.
#
# Usage: Animations.sh
# Binds: SUPER SHIFT A

set -euo pipefail

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
ANIMATIONS_DIR="${ANIMATIONS_DIR:-$HOME/.config/hypr/animations}"
ROFI_CONFIG="${ROFI_CONFIG:-$HOME/.config/rofi/config-Animations.rasi}"

# --- Notification helper ---
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"
NOTIF_ICON_ERROR="${NOTIF_ICON_ERROR:-${HOME}/.config/swaync/images/error.png}"

# notif <urgency> <icon> <title> <message> [timeout_ms]
notif() {
  local urgency="${1:-low}" icon="${2:-$NOTIF_ICON}" title="${3:-Notification}" msg="${4:-}" timeout="${5:-}"
  local args=(-a "Hyprland" -u "$urgency" -i "$icon")
  [[ -n "$timeout" ]] && args+=(-t "$timeout")
  fyi "${args[@]}" "$title" "$msg"
}

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi

# --- Validate animations directory ---
if [[ ! -d "$ANIMATIONS_DIR" ]]; then
  notif critical "$NOTIF_ICON_ERROR" "Animations" "Directory not found: $ANIMATIONS_DIR"
  exit 1
fi

# --- Build menu from available preset files (.lua or .conf) ---
# A shell glob is used (not `find`) so symlinked preset directories are traversed.
shopt -s nullglob
declare -A preset_files=()
preset_names=()
for preset in "$ANIMATIONS_DIR"/*.lua "$ANIMATIONS_DIR"/*.conf; do
  [[ -f "$preset" ]] || continue
  display="${preset##*/}" # basename
  display="${display%.*}" # strip extension
  preset_files["$display"]="$preset"
  preset_names+=("$display")
done

if [[ ${#preset_names[@]} -eq 0 ]]; then
  notif critical "$NOTIF_ICON_ERROR" "Animations" "No presets found in $ANIMATIONS_DIR"
  exit 1
fi

mapfile -t preset_names < <(printf '%s\n' "${preset_names[@]}" | sort -u)

# --- Rofi selection ---
chosen=$(printf '%s\n' "${preset_names[@]}" | rofi -i -dmenu -p "Animation:" -config "$ROFI_CONFIG" 2>/dev/null) || exit 0

if [[ -z "$chosen" ]]; then
  notif low "$NOTIF_ICON" "Animations" "No animation selected" 2000
  exit 0
fi

# --- Resolve the chosen preset file ---
preset_file="${preset_files[$chosen]}"
if [[ -z "$preset_file" || ! -f "$preset_file" ]]; then
  notif critical "$NOTIF_ICON_ERROR" "Animations" "Preset not found: $chosen"
  exit 1
fi

# Apply each Lua `hl.animation(...)` statement from the preset via `hyprctl eval`
applied=0
while IFS= read -r line; do
  # Skip comments and empty lines
  [[ "$line" =~ ^[[:space:]]*# ]] && continue
  [[ -z "${line// /}" ]] && continue

  if hyprctl eval "$line" >/dev/null 2>&1; then
    applied=$((applied + 1))
  else
    notif normal "$NOTIF_ICON_ERROR" "Animations" "Failed to apply: $line"
  fi
done <"$preset_file"

if [[ $applied -gt 0 ]]; then
  notif low "$NOTIF_ICON" "Animations" "$chosen — $applied settings applied" 3000
else
  notif normal "$NOTIF_ICON_ERROR" "Animations" "No settings applied from $chosen"
fi
