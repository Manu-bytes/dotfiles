#!/usr/bin/env bash
# Keybind browser popup (kitty + fzf)
# Extracts keybinds from the Hyprland Lua configuration and presents them in a
# standalone fzf popup hosted by kitty. It reuses the kitty-dropterm class for
# consistent geometry, but runs in its own kitty instance-group, so toggling the
# popup closed never affects the regular dropdown terminal and leaves no residue.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: KeyBindsFzf.sh
# Binds: SUPER H
#        Inside fzf:
#          Alt+1 key   Alt+2 modifiers   Alt+3 command
#          Alt+4 description (auto-shows it)   Alt+0 all fields
#          Alt+t toggle description column

set -euo pipefail

# --- Configuration ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HYPR_USERCONFIG="${HYPR_USERCONFIG:-$HOME/.config/hypr/UserConfig}"
DUMPER="$SCRIPT_DIR/keybinds_dump.lua"
FZF_THEME="${FZF_THEME:-$HOME/.config/wallust/colors-fzf.sh}"

POPUP_CLASS="kitty-dropterm"
POPUP_GROUP="keybinds-popup"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Locate a Lua interpreter ---
LUA_BIN=""
for candidate in lua luajit lua5.4 lua5.3; do
  if command -v "$candidate" >/dev/null 2>&1; then
    LUA_BIN="$candidate"
    break
  fi
done

# --- Inner mode: fzf runs inside the kitty popup --------------------------
if [[ "${1:-}" == "--inner" ]]; then
  # $FZF_WITH_NTH is expanded by fzf at runtime, not by this shell.
  # shellcheck disable=SC2016
  desc_toggle_bind='alt-t:transform:[[ "$FZF_WITH_NTH" = "1,2,3,4" ]] && echo "change-with-nth:1,2,3" || echo "change-with-nth:1,2,3,4"'

  # fzf option values legitimately contain commas (e.g. --with-nth=1,2,3).
  # shellcheck disable=SC2054
  fzf_args=(
    --delimiter='\t'
    --with-nth=1,2,3
    --no-multi
    --layout=reverse
    --info=inline
    --border=rounded
    --border-label=' Keybinds '
    --header='Alt+1 key · Alt+2 modifiers · Alt+3 command · Alt+4 description · Alt+0 all · Alt+t toggle description'
    --prompt='Keybinds> '
    --pointer='▶'
    --marker='✓'
    --bind='alt-1:change-nth(1)'
    --bind='alt-2:change-nth(2)'
    --bind='alt-3:change-nth(3)'
    --bind='alt-4:change-with-nth(1,2,3,4)+change-nth(4)'
    --bind='alt-0:change-nth(..)'
    --bind="$desc_toggle_bind"
  )
  if [[ -r "$FZF_THEME" ]]; then
    # shellcheck disable=SC1090
    . "$FZF_THEME"
    if [[ -n "${FZF_KEYBINDS_COLORS:-}" ]]; then
      fzf_args+=(--color="$FZF_KEYBINDS_COLORS")
    fi
  fi
  exec fzf "${fzf_args[@]}" < <("$LUA_BIN" "$DUMPER" "$HYPR_USERCONFIG" 2>/dev/null)
fi

# --- Dependency check ---
for cmd in kitty fzf; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    notif critical "Keybinds" "Missing dependency: $cmd"
    exit 1
  fi
done
if [[ -z "$LUA_BIN" ]]; then
  notif critical "Keybinds" "No Lua interpreter found"
  exit 1
fi

# --- Toggle behaviour: if our popup is already open, close only it --------
# Matches exclusively the dedicated instance-group, never the regular dropterm.
if pgrep -f -- "--instance-group ${POPUP_GROUP}" >/dev/null 2>&1; then
  pkill -f -- "--instance-group ${POPUP_GROUP}"
  exit 0
fi

# --- Verify the Lua configuration yields keybinds -------------------------
if ! binds=$("$LUA_BIN" "$DUMPER" "$HYPR_USERCONFIG" 2>/dev/null) || [[ -z "$binds" ]]; then
  notif critical "Keybinds" "No keybinds found"
  exit 1
fi

# --- Launch the popup in a dedicated kitty instance-group -----------------
exec kitty \
  --single-instance \
  --instance-group "$POPUP_GROUP" \
  --class "$POPUP_CLASS" \
  --title "Keybinds" \
  "$SCRIPT_DIR/KeyBindsFzf.sh" --inner
