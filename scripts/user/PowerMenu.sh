#!/usr/bin/env bash
# Rofi power menu (replaces wlogout)
# Visual structure adapted from adi1090x style-5 (icon row + System badge /
# prompt header + footer message); styled by the dynamic theme
# (config-power.rasi -> master-config.rasi -> wallust).
#
# Usage: PowerMenu.sh
# Binds: CTRL ALT P

set -euo pipefail

ROFI_CONFIG="${ROFI_CONFIG:-$HOME/.config/rofi/config-power.rasi}"

# --- System info for the prompt/message ---
host="$(uname -n)"
lastlogin="$(last "$USER" 2>/dev/null | head -n1 | tr -s ' ' | cut -d' ' -f5,6,7)"
uptime="$(uptime -p 2>/dev/null | sed -e 's/up //g')"
: "${lastlogin:=unknown}"

# --- Nerd Font glyphs ---
GLYPH_LOCK='󰌾'
GLYPH_SUSPEND='󰤄'
GLYPH_LOGOUT='󰍃'
GLYPH_REBOOT='󰜉'
GLYPH_SHUTDOWN='󰐥'
GLYPH_YES=''
GLYPH_NO=''

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="${XDG_CURRENT_DESKTOP:-Hyprland}"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Dependency check (the compositor command follows the running session) ---
COMPOSITOR_CMDS=(rofi systemctl)
if [[ -n "${SWAYSOCK:-}" ]]; then
  COMPOSITOR_CMDS+=(swaymsg)
else
  COMPOSITOR_CMDS+=(hyprctl)
fi
for cmd in "${COMPOSITOR_CMDS[@]}"; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    notif critical "Power menu" "Missing dependency: $cmd"
    exit 1
  fi
done

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true

# --- Confirm <question> ---
confirm() {
  local answer
  answer=$(printf '%s\n%s\n' "$GLYPH_YES" "$GLYPH_NO" |
    rofi -dmenu -no-custom -i \
      -theme-str 'listview { columns: 2; lines: 1; }' \
      -p "$1" -config "$ROFI_CONFIG" 2>/dev/null) || return 1
  [[ "$answer" == "$GLYPH_YES" ]]
}

# --- Main menu (glyph-only icon row) ---
choice=$(printf '%s\n%s\n%s\n%s\n%s\n' \
  "$GLYPH_LOCK" "$GLYPH_SUSPEND" "$GLYPH_LOGOUT" "$GLYPH_REBOOT" "$GLYPH_SHUTDOWN" |
  rofi -dmenu -no-custom -i \
    -p "$USER@$host" \
    -mesg "Last Login: $lastlogin  |  Uptime: $uptime" \
    -config "$ROFI_CONFIG" 2>/dev/null) || exit 0

if [[ -z "$choice" ]]; then
  exit 0
fi

case "$choice" in
"$GLYPH_SUSPEND")
  systemctl suspend
  ;;
"$GLYPH_LOCK")
  if [[ -n "${SWAYSOCK:-}" ]]; then
    if ! pidof swaylock >/dev/null 2>&1; then
      swaylock -f &
      disown
    fi
  else
    if ! pidof hyprlock >/dev/null 2>&1; then
      hyprlock -q &
      disown
    fi
  fi
  ;;
"$GLYPH_LOGOUT")
  if confirm "Logout?"; then
    if [[ -n "${SWAYSOCK:-}" ]]; then
      swaymsg exit
    else
      hyprctl dispatch 'hl.dsp.exit()'
    fi
  fi
  ;;
"$GLYPH_REBOOT")
  if confirm "Reboot?"; then systemctl reboot; fi
  ;;
"$GLYPH_SHUTDOWN")
  if confirm "Power off?"; then systemctl poweroff; fi
  ;;
esac
