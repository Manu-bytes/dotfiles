#!/usr/bin/env bash
# Rofi calculator (rofi-calc plugin)
# Launches the rofi-calc plugin, which solves expressions live with qalculate.
# It is started with the shared rofi theme, so it matches the rest of the menus
# (config-calc.rasi -> master-config.rasi -> wallust).
# Inspired by JaKooLit (https://github.com/JaKooLit).
#
# Usage: RofiCalc.sh
# Binds: SUPER ALT C
#        Enter        select a history entry
#        Ctrl+Return  copy the current result to the clipboard

set -euo pipefail

# --- Configuration ---
ROFI_CONFIG="${ROFI_CONFIG:-$HOME/.config/rofi/config-calc.rasi}"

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

# --- Dependency check: rofi + the rofi-calc plugin (calc mode) ---
if ! command -v rofi >/dev/null 2>&1; then
  notif critical "Calculator" "rofi is not installed"
  exit 1
fi

plugin_found=""
for dir in /usr/lib/rofi /usr/lib64/rofi "$HOME/.local/lib/rofi"; do
  if [[ -e "$dir/libcalc.so" ]]; then
    plugin_found="yes"
    break
  fi
done
if [[ -z "$plugin_found" ]]; then
  notif critical "Calculator" "rofi-calc plugin not found (libcalc.so)"
  exit 1
fi

# --- Copy the result to the clipboard via Ctrl+Return (when wl-copy exists) ---
calc_cmd=()
if command -v wl-copy >/dev/null 2>&1; then
  calc_cmd=(-calc-command "echo -n '{result}' | wl-copy")
fi

# --- Launch rofi-calc ---
exec rofi -show calc -modi calc \
  -no-show-match -no-sort \
  -config "$ROFI_CONFIG" \
  "${calc_cmd[@]}"
