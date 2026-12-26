#!/usr/bin/env bash
# Media controls via playerctl
# Play, pause, next, previous, stop with notifications.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: MediaCtrl.sh [--nxt|--prv|--pause|--stop]

set -euo pipefail

# --- Configuration ---
NOTIF_ICON="${HOME}/.config/swaync/icons/music.png"

# --- Resolve the active media player ---
# playerctl defaults to the first available instance, which is often a browser
# tab rather than the music player, leaving the OSD blank on pause/skip. Pin
# the first Playing (else Paused) instance and target it explicitly: playerctl
# v2.4.1 ignores the PLAYERCTL_PLAYER environment variable, so -p is required.
if [[ -z "${PLAYERCTL:-}" ]]; then
  while IFS= read -r candidate; do
    case "$(playerctl -p "$candidate" status 2>/dev/null)" in
    Playing)
      PLAYERCTL="$candidate"
      break
      ;;
    Paused) [[ -n "${PLAYERCTL:-}" ]] || PLAYERCTL="$candidate" ;;
    esac
  done < <(playerctl -l 2>/dev/null)
fi

# --- Notification helper (transient OSD: bypasses the swaync tray/history) ---
# SWAYNC_NO_SCRIPT keeps swaync from layering its notification-sound hook
# (fallback beep) over this transient OSD.
notif() {
  fyi --transient -H boolean:SWAYNC_NO_SCRIPT:true -u low -t 1500 -i "$NOTIF_ICON" "$1" "$2" 2>/dev/null || true
}

# --- Show current track info ---
show_status() {
  local status
  status=$(playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} status 2>/dev/null) || return
  case "$status" in
  Playing)
    local title artist
    title=$(playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} metadata title 2>/dev/null) || title="Unknown"
    artist=$(playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} metadata artist 2>/dev/null) || artist="Unknown"
    notif "Now Playing:" "$title — $artist"
    ;;
  Paused)
    notif "Playback:" "Paused"
    ;;
  esac
}

# --- Wait until the active player settles on a new track ---
# MPRIS updates mpris:trackid ahead of title/artist, so polling on trackid
# and then yielding once keeps the OSD from rendering the previous track.
# The pre-skip trackid must come from the caller: reading it here would race
# the MPRIS signal and could already return the new track.
wait_track() {
  local prev="$1" cur i
  [[ -n "$prev" ]] || return 0
  for ((i = 0; i < 20; i++)); do
    sleep 0.05
    cur=$(playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} metadata mpris:trackid 2>/dev/null) || return 0
    [[ "$cur" != "$prev" ]] && {
      sleep 0.05
      return 0
    }
  done
  return 0
}

# --- Main ---
case "${1:-}" in
--nxt)
  prev=$(playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} metadata mpris:trackid 2>/dev/null) || prev=""
  playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} next 2>/dev/null && wait_track "$prev" && show_status
  ;;
--prv)
  prev=$(playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} metadata mpris:trackid 2>/dev/null) || prev=""
  playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} previous 2>/dev/null && wait_track "$prev" && show_status
  ;;
--pause)
  playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} play-pause 2>/dev/null && show_status
  ;;
--stop)
  playerctl ${PLAYERCTL:+-p "$PLAYERCTL"} stop 2>/dev/null && notif "Playback:" "Stopped"
  ;;
*)
  echo "Usage: $0 [--nxt|--prv|--pause|--stop]"
  exit 1
  ;;
esac
