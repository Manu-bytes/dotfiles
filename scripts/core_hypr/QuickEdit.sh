#!/usr/bin/env bash
# Quick Edit menu for Hyprland Lua config
# Rofi menu to view/edit the modular Lua config files.
# Adapted from JaKooLit's .conf-based version to Lua structure.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: QuickEdit.sh
# Binds: SUPER E

set -euo pipefail

# --- Configuration ---
EDIT="${EDITOR:-nano}"
TERMINAL="${TERMINAL:-kitty}"
HYP_DIR="${HYP_DIR:-$HOME/.config/hypr}"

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
pidof rofi >/dev/null 2>&1 && pkill rofi

# --- Menu entries: label → relative path from hypr/ ---
declare -A files=(
  ["1. View / Edit  Hyprland Main"]="hyprland.lua"
  ["2. View / Edit  Monitors"]="UserConfig/monitors.lua"
  ["3. View / Edit  Variables"]="UserConfig/variables.lua"
  ["4. View / Edit  Input"]="UserConfig/input.lua"
  ["5. View / Edit  General"]="UserConfig/general.lua"
  ["6. View / Edit  Decoration"]="UserConfig/decoration.lua"
  ["7. View / Edit  Animations"]="UserConfig/animations.lua"
  ["8. View / Edit  Keybinds"]="UserConfig/keybinds.lua"
  ["9. View / Edit  Window Rules"]="UserConfig/window-rules.lua"
  ["10. View / Edit  Workspace Rules"]="UserConfig/workspace-rules.lua"
  ["11. View / Edit  Environment"]="UserConfig/environment.lua"
  ["12. View / Edit  Startup Apps"]="UserConfig/startup.lua"
  ["13. View / Edit  Permissions"]="UserConfig/permissions.lua"
)

# --- Build sorted menu ---
mapfile -t menu_entries < <(printf '%s\n' "${!files[@]}" | sort)

# --- Rofi selection ---
choice=$(printf '%s\n' "${menu_entries[@]}" | rofi -i -dmenu -p "Edit:" -config "${HYP_DIR}/../rofi/config-compact.rasi" 2>/dev/null) || exit 0

if [[ -z "$choice" ]]; then
  exit 0
fi

# --- Resolve file path ---
rel_path="${files[$choice]}"
full_path="${HYP_DIR}/${rel_path}"

if [[ ! -f "$full_path" ]]; then
    notif normal "QuickEdit" "File not found: $rel_path"
  exit 1
fi

# --- Open in editor ---
"$TERMINAL" -e "$EDIT" "$full_path"
