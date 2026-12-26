#!/usr/bin/env bash
# Clipboard manager (cliphist + rofi)
# Duplicates a selected clipboard entry and pipes to wl-copy.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: ClipManager.sh
# Binds: SUPER ALT V
#        CTRL DEL  - delete the selected entry
#        ALT  DEL  - wipe the whole clipboard history

set -euo pipefail

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Dependency check ---
for cmd in cliphist rofi wl-copy; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing: $cmd" >&2
    exit 1
  }
done

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi

# --- Action loop ---
# rofi exit codes: 0 accepted | 1 cancelled | 10 kb-custom-1 (CTRL DEL) | 11 kb-custom-2 (ALT DEL)
while true; do
  if selected=$(cliphist list | rofi -dmenu \
        -p "Clipboard:" \
        -kb-custom-1 "Control-Delete" \
        -kb-custom-2 "Alt-Delete" \
        -config "${HOME}/.config/rofi/config-clipboard.rasi" 2>/dev/null); then
    rc=0
  else
    rc=$?
  fi

  case "$rc" in
    0)
      if [[ -z "$selected" ]]; then continue; fi
      printf '%s\n' "$selected" | cliphist decode | wl-copy
      notif low "Clipboard" "Copied to clipboard" 2500
      exit 0
      ;;
    1)
      exit 0
      ;;
    10)
      if [[ -z "$selected" ]]; then continue; fi
      printf '%s\n' "$selected" | cliphist delete
      notif low "Clipboard" "Entry deleted" 2500
      ;;
    11)
      cliphist wipe
      notif low "Clipboard" "History wiped" 2500
      ;;
    *)
      exit 0
      ;;
  esac
done
