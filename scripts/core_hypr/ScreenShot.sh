#!/usr/bin/env bash
# Screenshot utility (grim + slurp + swappy)
# Supports full screen, area selection, active window, and delayed captures.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: ScreenShot.sh [--now|--in5|--in10|--win|--area|--active|--swappy]
# Binds: Defined in keybinds.lua

set -euo pipefail

# --- Configuration ---
NOTIF_ICON="${HOME}/.config/swaync/images/3e.svg"
SAVE_DIR="$(xdg-user-dir Pictures 2>/dev/null || echo "$HOME/Pictures")/Screenshots"
TIMESTAMP=$(date "+%d-%b_%H-%M-%S")
FILE="Screenshot_${TIMESTAMP}_${RANDOM}.png"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="${XDG_CURRENT_DESKTOP:-Hyprland}"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Transient OSD notification (bypasses the tray/history) ---
osd() { fyi --transient -a "$NOTIF_APP" -u low -t "${3:-1000}" -i "$NOTIF_ICON" "$1" "$2"; }

# --- Ensure save directory exists ---
mkdir -p "$SAVE_DIR"

# --- Notification helper with actions ---
notify_shot() {
  local msg="$1" file_path="$2"
  local resp
  resp=$(fyi -a "$NOTIF_APP" -t 10000 -A "action1:Open" -A "action2:Delete" \
    -i "$NOTIF_ICON" "Screenshot" "$msg" 2>/dev/null) || true
  case "$resp" in
  action1) [[ -n "$file_path" && -e "$file_path" ]] && xdg-open "$file_path" & ;;
  action2) [[ -n "$file_path" && -e "$file_path" ]] && rm -f "$file_path" & ;;
  esac
}

# --- Countdown ---
countdown() {
  local sec=$1
  for ((i = sec; i >= 1; i--)); do
    osd "Screenshot" "in: $i secs" 1000
    sleep 1
  done
}

# --- Capture: full screen ---
shot_now() {
  cd "$SAVE_DIR" && grim - | tee "$FILE" | wl-copy
  sleep 1
  notify_shot "Saved" "$SAVE_DIR/$FILE"
}

# --- Capture: delayed ---
shot_delayed() {
  local delay=$1
  countdown "$delay"
  cd "$SAVE_DIR" && grim - | tee "$FILE" | wl-copy
  sleep 1
  notify_shot "Saved" "$SAVE_DIR/$FILE"
}

# --- Capture: active window ---
shot_active() {
  local class geometry
  if [[ -n "${SWAYSOCK:-}" ]]; then
    # sway: the focused view from the tree (app_id, or XWayland class)
    local focused
    focused=$(swaymsg -t get_tree 2>/dev/null |
      jq -c '[.. | objects | select(.focused? == true and .type? == "con")][0] // empty')
    class=$(jq -r '.app_id // .window_properties.class // "unknown"' <<<"$focused")
    geometry=$(jq -r '.rect | "\(.x),\(.y) \(.width)x\(.height)"' <<<"$focused")
  else
    class=$(hyprctl -j activewindow 2>/dev/null | jq -r '.class // "unknown"')
    geometry=$(hyprctl -j activewindow 2>/dev/null |
      jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
  fi
  local active_file="Screenshot_${TIMESTAMP}_${class}.png"
  local active_path="$SAVE_DIR/$active_file"

  printf '%s' "$geometry" | grim -g - "$active_path" 2>/dev/null

  if [[ -s "$active_path" ]]; then
    wl-copy <"$active_path"
    sleep 1
    notify_shot "Saved" "$active_path"
  else
    notif normal "Screenshot" "Failed to capture active window"
  fi
}

# --- Capture: focused window (geometry via the compositor) ---
shot_focused() {
  local w_pos w_size
  if [[ -n "${SWAYSOCK:-}" ]]; then
    # sway: focused view rect from the tree
    local rect
    rect=$(swaymsg -t get_tree 2>/dev/null |
      jq -r '[.. | objects | select(.focused? == true and .type? == "con")][0].rect | "\(.x),\(.y) \(.width)x\(.height)"')
    if [[ -z "$rect" || "$rect" == *null* ]]; then
      w_pos="" w_size="" # no focused view — the guard below reports failure
    else
      w_pos="${rect%% *}"
      w_size="${rect##* }"
    fi
  else
    w_pos=$(hyprctl activewindow 2>/dev/null | grep 'at:' | head -1 | cut -d':' -f2 | tr -d ' ')
    w_size=$(hyprctl activewindow 2>/dev/null | grep 'size:' | head -1 | cut -d':' -f2 | tr -d ' ' | sed 's/,/x/')
  fi

  if [[ -n "$w_pos" && -n "$w_size" ]]; then
    cd "$SAVE_DIR" && grim -g "$w_pos $w_size" - | tee "$FILE" | wl-copy
    sleep 1
    notify_shot "Saved" "$SAVE_DIR/$FILE"
  fi
}

# --- Capture: area selection ---
shot_area() {
  local tmpfile
  tmpfile=$(mktemp)
  grim -g "$(slurp)" - >"$tmpfile" 2>/dev/null

  if [[ -s "$tmpfile" ]]; then
    wl-copy <"$tmpfile"
    mv "$tmpfile" "$SAVE_DIR/$FILE"
    sleep 1
    notify_shot "Saved" "$SAVE_DIR/$FILE"
  else
    rm -f "$tmpfile"
  fi
}

# --- Capture: area → swappy ---
shot_swappy() {
  local tmpfile
  tmpfile=$(mktemp)
  grim -g "$(slurp)" - >"$tmpfile" 2>/dev/null

  if [[ -s "$tmpfile" ]]; then
    notif low "Screenshot" "Captured — opening Swappy" 2000
    swappy -f <"$tmpfile" 2>/dev/null
  else
    rm -f "$tmpfile"
  fi
}

# --- Main ---
case "${1:---help}" in
--now) shot_now ;;
--in5) shot_delayed 5 ;;
--in10) shot_delayed 10 ;;
--win) shot_focused ;;
--active) shot_active ;;
--area) shot_area ;;
--swappy) shot_swappy ;;
--help | *)
  echo "Usage: $0 [--now|--in5|--in10|--win|--active|--area|--swappy]"
  exit 1
  ;;
esac
