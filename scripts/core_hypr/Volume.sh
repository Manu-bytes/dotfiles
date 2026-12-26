#!/usr/bin/env bash
# Volume and microphone control via wpctl
# Full audio control: volume up/down, mute, mic toggle with notifications.
# Original: JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes with wpctl.
#
# Usage: Volume.sh [--get|--inc|--dec|--toggle|--toggle-mic|--get-icon|--mic-inc|--mic-dec]

set -euo pipefail

# --- Configuration ---
ICON_DIR="${HOME}/.config/swaync/icons"
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"

# --- Safely Extract Physical Hardware IDs ---
resolve_ids() {
  local SINK_ID SOURCE_ID

  SINK_ID=$( (wpctl inspect @DEFAULT_AUDIO_SINK@ 2>/dev/null || true) | (grep "node.driver-id" || true) | cut -d '"' -f 2)
  if [[ "$SINK_ID" =~ ^[0-9]+$ ]]; then
    SINK="$SINK_ID"
  else
    SINK="@DEFAULT_AUDIO_SINK@"
  fi

  SOURCE_ID=$( (wpctl inspect @DEFAULT_AUDIO_SOURCE@ 2>/dev/null || true) | (grep "node.driver-id" || true) | cut -d '"' -f 2)
  if [[ "$SOURCE_ID" =~ ^[0-9]+$ ]]; then
    SOURCE="$SOURCE_ID"
  else
    SOURCE="@DEFAULT_AUDIO_SOURCE@"
  fi
}

# Initialization for one-time calls (volume buttons, mute, etc.)
resolve_ids

# --- Transient OSD notification ---
# The SWAYNC_NO_SCRIPT boolean hint keeps swaync from re-triggering the
# notification-sound hook on this transient OSD, which used to layer a second
# fallback beep over Sounds.sh's audio-volume-change.
osd() {
  fyi --transient -H boolean:SWAYNC_NO_SCRIPT:true -t 1000 -i "$1" "$2" "$3" 2>/dev/null || true
}

# --- Parse wpctl get-volume output ---
parse_volume() {
  local target="$1"
  local output vol muted

  output=$(wpctl get-volume "$target" 2>/dev/null || true)
  if [[ -z "$output" ]]; then
    echo "0|1"
    return
  fi

  vol=$(echo "$output" | awk '{if ($2 != "") printf "%d", $2 * 100; else print "0"}')
  if echo "$output" | grep -q "\[MUTED\]"; then
    muted=1
  else
    muted=0
  fi

  if [[ ! "$vol" =~ ^[0-9]+$ ]]; then
    vol=0
  fi

  echo "${vol}|${muted}"
}

# --- Get volume (formatted) ---
get_volume() {
  local result vol muted
  result=$(parse_volume "$SINK")
  vol=$(echo "$result" | cut -d'|' -f1)
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 || "$vol" -eq 0 ]]; then
    echo "Muted"
  else
    echo "${vol} %"
  fi
}

# --- Get volume icon ---
get_icon() {
  local result vol muted
  result=$(parse_volume "$SINK")
  vol=$(echo "$result" | cut -d'|' -f1)
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 || "$vol" -eq 0 ]]; then
    echo "${ICON_DIR}/volume-mute.png"
  elif [[ "$vol" -le 30 ]]; then
    echo "${ICON_DIR}/volume-low.png"
  elif [[ "$vol" -le 60 ]]; then
    echo "${ICON_DIR}/volume-mid.png"
  else
    echo "${ICON_DIR}/volume-high.png"
  fi
}

# --- Notify volume ---
notify_volume() {
  local vol icon
  vol=$(get_volume)
  icon=$(get_icon)
  if [[ "$vol" == "Muted" ]]; then
    osd "$icon" "Volume" "Muted"
  else
    osd "$icon" "Volume" "$vol"
  fi
  # Single source of audio feedback for the whole volume OSD (up/down/mute).
  [[ -x "${SCRIPTSDIR}/Sounds.sh" ]] && "${SCRIPTSDIR}/Sounds.sh" --volume 2>/dev/null || true
}

# --- Toggle mute ---
toggle_mute() {
  wpctl set-mute "$SINK" toggle 2>/dev/null || true
  notify_volume
}

# --- Increase volume ---
inc_volume() {
  local result muted
  result=$(parse_volume "$SINK")
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 ]]; then
    toggle_mute
  else
    wpctl set-volume -l 1.5 "$SINK" 5%+ 2>/dev/null || true
    notify_volume
  fi
}

# --- Decrease volume ---
dec_volume() {
  local result muted
  result=$(parse_volume "$SINK")
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 ]]; then
    toggle_mute
  else
    wpctl set-volume "$SINK" 5%- 2>/dev/null || true
    notify_volume
  fi
}

# --- Get microphone volume (formatted) ---
get_mic_volume() {
  local result vol muted
  result=$(parse_volume "$SOURCE")
  vol=$(echo "$result" | cut -d'|' -f1)
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 || "$vol" -eq 0 ]]; then
    echo "Muted"
  else
    echo "${vol} %"
  fi
}

# --- Get microphone icon ---
get_mic_icon() {
  local result vol muted
  result=$(parse_volume "$SOURCE")
  vol=$(echo "$result" | cut -d'|' -f1)
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 || "$vol" -eq 0 ]]; then
    echo "${ICON_DIR}/microphone-mute.png"
  else
    echo "${ICON_DIR}/microphone.png"
  fi
}

# --- Notify microphone ---
notify_mic() {
  local vol icon
  vol=$(get_mic_volume)
  icon=$(get_mic_icon)
  osd "$icon" "Mic" "$vol"
}

# --- Toggle microphone ---
toggle_mic() {
  local result muted
  result=$(parse_volume "$SOURCE")
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 ]]; then
    wpctl set-mute "$SOURCE" 0 2>/dev/null || true
    osd "${ICON_DIR}/microphone.png" "Microphone" "Switched ON"
  else
    wpctl set-mute "$SOURCE" 1 2>/dev/null || true
    osd "${ICON_DIR}/microphone-mute.png" "Microphone" "Switched OFF"
  fi
}

# --- Increase mic volume ---
inc_mic() {
  local result muted
  result=$(parse_volume "$SOURCE")
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 ]]; then
    toggle_mic
  else
    wpctl set-volume -l 1 "$SOURCE" 5%+ 2>/dev/null || true
    notify_mic
  fi
}

# --- Decrease mic volume ---
dec_mic() {
  local result muted
  result=$(parse_volume "$SOURCE")
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 ]]; then
    toggle_mic
  else
    wpctl set-volume "$SOURCE" 5%- 2>/dev/null || true
    notify_mic
  fi
}

# --- Waybar status payload (JSON) ---
get_status_json() {
  local result vol muted status icon text
  result=$(parse_volume "$SINK")
  vol=$(echo "$result" | cut -d'|' -f1)
  muted=$(echo "$result" | cut -d'|' -f2)

  if [[ "$muted" -eq 1 ]]; then
    status="󰖁"
    text=" 0%"
  elif [[ "$vol" -eq 0 ]]; then
    status=""
    text=" 0%"
  elif [[ "$vol" -le 30 ]]; then
    status=""
    text=" $vol%"
  elif [[ "$vol" -le 60 ]]; then
    status="󰕾"
    text=" $vol%"
  else
    status=""
    text=" $vol%"
  fi

  printf '{"text":"%s", "alt":"%s ", "percentage":%d, "tooltip":"Volume: %d%%"}\n' "$text" "$status" "$vol" "$vol"
}

# --- Waybar follow mode (event-driven via pactl subscribe) ---
emit_status() {
  local sink_id="$1"
  local output vol muted icon text

  output=$(wpctl get-volume "$sink_id" 2>/dev/null || true)
  vol=$(echo "$output" | awk '{if ($2 != "") printf "%d", $2 * 100; else print "0"}')
  if echo "$output" | grep -q "\[MUTED\]"; then
    muted=1
  else
    muted=0
  fi
  [ -z "$vol" ] && vol=0

  if [ "$muted" -eq 1 ]; then
    icon="<span foreground='#7aa2f7' font='11'>󰖁</span>"
    text=" 0%"
  elif [ "$vol" -eq 0 ]; then
    icon="<span foreground='#7aa2f7' font='11'></span>"
    text=" 0%"
  elif [ "$vol" -le 30 ]; then
    icon="<span foreground='#9ece6a' font='11'></span>"
    text=" $vol%"
  elif [ "$vol" -le 65 ]; then
    icon="<span foreground='#e0af68' font='11'>󰕾</span>"
    text=" $vol%"
  else
    icon="<span foreground='#f7768e' font='11'></span>"
    text=" $vol%"
  fi

  printf '{"text":"%s", "alt":"%s ", "percentage":%d, "tooltip":"Volume: %d%%"}\n' \
    "$text" "$icon" "$vol" "$vol"
}

follow_mode() {
  # 1. Startup wait loop (max. 15 seconds)
  # Prevents selecting an orphaned node by giving Carla time to route the hardware
  for _ in {1..15}; do
    resolve_ids
    if [[ "$SINK" != "@DEFAULT_AUDIO_SINK@" ]]; then
      break
    fi
    sleep 1
  done

  emit_status "$SINK"

  # 2. Continuous event loop
  pactl subscribe 2>/dev/null | grep --line-buffered "sink" | while IFS= read -r line; do
    # Re-evaluate the IDs on every event to ensure synchronization
    # in case Carla restarts or peripherals change
    resolve_ids
    emit_status "$SINK"
  done
}

# --- Main ---
case "${1:---help}" in
--get) get_volume ;;
--status) get_status_json ;;
--follow) follow_mode ;;
--inc) inc_volume ;;
--dec) dec_volume ;;
--toggle) toggle_mute ;;
--toggle-mic) toggle_mic ;;
--get-icon) get_icon ;;
--mic-inc) inc_mic ;;
--mic-dec) dec_mic ;;
*)
  echo "Usage: $0 [--get|--status|--follow|--inc|--dec|--toggle|--toggle-mic|--get-icon|--mic-inc|--mic-dec]"
  exit 1
  ;;
esac
