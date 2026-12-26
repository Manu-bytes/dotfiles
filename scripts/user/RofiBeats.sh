#!/usr/bin/env bash
# Rofi music player (local + online)
# Browse and play local music or online stations via rofi + mpv.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: RofiBeats.sh

set -euo pipefail

# --- Configuration ---
SLAVE="/mnt/slave"
MUSIC_DIR="${SLAVE}/Music/"
HOME_MUSIC_DIR="${HOME}/Music"
ICON_DIR="${HOME}/.config/swaync/icons"
NOTIF_ICON="${ICON_DIR}/music.png"
ROFI_DIR="${ROFI_DIR:-${HOME}/.config/rofi}"
ROFI_CONFIG="${ROFI_CONFIG:-${ROFI_DIR}/config-rofi-Beats.rasi}"
ROFI_MENU_CONFIG="${ROFI_MENU_CONFIG:-${ROFI_DIR}/config-rofi-Beats-menu.rasi}"
ONLINE_MUSIC_LIST="${ONLINE_MUSIC_LIST:-${ROFI_DIR}/online_music.list}"
EXIFTOOL="${EXIFTOOL:-/opt/Image-ExifTool/exiftool}"
DISPLAY_MODE="filename"

# --- Online stations, loaded from ${ONLINE_MUSIC_LIST} (format: "Name|URL") ---
declare -A ONLINE_MUSIC=()
load_online_music() {
  local list="${1:-$ONLINE_MUSIC_LIST}" line name url
  ONLINE_MUSIC=()
  [[ -f "$list" ]] || return 1

  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"                            # tolerate CRLF
    [[ "$line" =~ ^[[:space:]]*(#|$) ]] && continue # skip blanks/comments
    [[ "$line" != *"|"* ]] && continue              # require "Name|URL"
    name="${line%%|*}"
    url="${line#*|}"
    [[ -z "$name" || -z "$url" ]] && continue
    ONLINE_MUSIC["$name"]="$url"
  done <"$list"

  [[ ${#ONLINE_MUSIC[@]} -gt 0 ]]
}

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
NOTIF_APP="Hyprland"
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}" icon="${5:-$NOTIF_ICON}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$icon")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Metadata cache file ---
get_metadata_file() {
  local dir="$1" dir_name
  dir_name=$(basename "$dir")
  echo "${dir}/.music_${dir_name}.json"
}

# --- Populate local music array ---
populate_local_music() {
  local dir="$1"
  LOCAL_MUSIC=() FILENAMES=() DISPLAYNAMES=()

  mapfile -d '' music_files < <(find "$dir" -type f \( -iname '*.mp3' -o -iname '*.flac' -o -iname '*.wav' -o -iname '*.ogg' -o -iname '*.opus' -o -iname '*.m4a' \) -print0 2>/dev/null | sort -zV)
  [[ ${#music_files[@]} -eq 0 ]] && return

  local meta_file
  meta_file=$(get_metadata_file "$dir")

  # Generate JSON metadata if missing
  if [[ ! -s "$meta_file" ]] && command -v "$EXIFTOOL" >/dev/null 2>&1; then
    notif low "Music" "Updating metadata..." 3000 "${ICON_DIR}/music.png"
    "$EXIFTOOL" -fast2 -j -q -q -Artist -Title -SourceFile "${music_files[@]}" >"$meta_file" 2>/dev/null
  fi

  # Parse metadata with jq
  if [[ -f "$meta_file" ]] && command -v jq >/dev/null 2>&1; then
    while IFS=$'\t' read -r file artist title; do
      local fname display
      fname=$(basename "$file")
      if [[ -n "$title" ]]; then
        display="${artist:+$artist - }${title:-$fname}"
      else
        display="$fname"
      fi
      LOCAL_MUSIC+=("$file")
      FILENAMES+=("$fname")
      DISPLAYNAMES+=("$display")
    done < <(jq -r '.[] | [.SourceFile, (.Artist // ""), (.Title // "")] | @tsv' "$meta_file" 2>/dev/null)
  fi
}

# --- Select a subfolder from the music archive ---
select_subfolder() {
  local base="${1:-$MUSIC_DIR}"
  local choice selected_folder folder folder_name
  local -A folder_paths=()
  local subfolders=()

  while IFS= read -r folder; do
    folder_name=$(basename "$folder")
    subfolders+=("󰉋 $folder_name")
    folder_paths["󰉋 $folder_name"]="$folder"
  done < <(find "$base" -mindepth 1 -type d 2>/dev/null | sort -V)

  [[ ${#subfolders[@]} -eq 0 ]] && return

  subfolders+=(" Back")
  choice=$(printf '%s\n' "${subfolders[@]}" | rofi -i -dmenu -config "$ROFI_CONFIG" -p "Select Subfolder" 2>/dev/null) || return 0
  [[ -z "$choice" || "$choice" == " Back" ]] && return

  selected_folder="${folder_paths[$choice]}"
  [[ -n "$selected_folder" ]] && printf '%s' "$selected_folder"
}

# --- Play local music ---
play_local_music() {
  local dir="$1" root="${2:-$MUSIC_DIR}"
  populate_local_music "$dir"
  [[ ${#LOCAL_MUSIC[@]} -eq 0 ]] && {
    notif normal "Music" "No files found"
    return
  }

  while true; do
    local toggle_label=" Toggle display: $DISPLAY_MODE"
    local refresh_label="󰑐 Refresh Metadata"

    local music_list
    if [[ "$DISPLAY_MODE" == "filename" ]]; then
      music_list=$(printf '%s\n' "${FILENAMES[@]}")
    else
      music_list=$(printf '%s\n' "${DISPLAYNAMES[@]}")
    fi

    local choice
    choice=$(printf " Back\n%s\n%s\n%s\n" "$refresh_label" "$toggle_label" "$music_list" | rofi -i -dmenu -config "$ROFI_CONFIG" -p "Local Music" 2>/dev/null) || break
    [[ -z "$choice" ]] && break

    case "$choice" in
    " Back")
      local selected_folder
      selected_folder=$(select_subfolder "$root")
      [[ -n "$selected_folder" ]] && play_local_music "$selected_folder" "$root"
      break
      ;;
    "$refresh_label")
      local meta_file
      meta_file=$(get_metadata_file "$dir")
      : >"$meta_file"
      populate_local_music "$dir"
      ;;
    "$toggle_label")
      [[ "$DISPLAY_MODE" == "filename" ]] && DISPLAY_MODE="artist_title" || DISPLAY_MODE="filename"
      ;;
    *)
      for i in "${!FILENAMES[@]}"; do
        local current_name
        [[ "$DISPLAY_MODE" == "filename" ]] && current_name="${FILENAMES[$i]}" || current_name="${DISPLAYNAMES[$i]}"
        if [[ "$current_name" == "$choice" ]]; then
          notif normal "Now Playing:" "${DISPLAYNAMES[$i]}"
          mpv --playlist-start="$i" --loop-playlist --vid=no "${LOCAL_MUSIC[@]}" 2>/dev/null
          break
        fi
      done
      ;;
    esac
  done
}

# --- Play a single online station by name ---
play_online_station() {
  local name="$1" link="${ONLINE_MUSIC[$1]:-}"
  [[ -z "$link" ]] && return 0
  notif normal "Now Playing:" "$name"
  if printf '%s\n' "$link" | grep -qiE '^(https?://)?(www\.)?(youtube\.com|youtu\.be)'; then
    mpv --ytdl --no-video --aid=1 "$link" 2>/dev/null
  else
    mpv --shuffle --no-video "$link" 2>/dev/null
  fi
}

# --- Play online music (pick from list) ---
play_online_music() {
  if ! load_online_music; then
    notif normal "Music" "No online playlist at $ONLINE_MUSIC_LIST"
    return 0
  fi

  while true; do
    local choice
    choice=$(printf " Back\n%s\n" "$(printf '%s\n' "${!ONLINE_MUSIC[@]}" | sort -V)" | rofi -i -dmenu -config "$ROFI_CONFIG" -p "Online Music" 2>/dev/null) || break
    [[ -z "$choice" ]] && break
    [[ "$choice" == " Back" ]] && break
    play_online_station "$choice"
  done
}

# --- Add a station to the online list ---
add_online_station() {
  local name url
  name=$(printf '' | rofi -dmenu -config "$ROFI_CONFIG" -p "Station name" 2>/dev/null) || return 0
  [[ -z "$name" ]] && return 0
  url=$(printf '' | rofi -dmenu -config "$ROFI_CONFIG" -p "Station URL" 2>/dev/null) || return 0
  [[ -z "$url" ]] && return 0

  mkdir -p "$(dirname "$ONLINE_MUSIC_LIST")"
  printf '%s|%s\n' "$name" "$url" >>"$ONLINE_MUSIC_LIST"
  notif low "Music" "Added: $name" 2500
}

# --- Delete a station from the online list ---
delete_online_station() {
  if ! load_online_music; then
    notif normal "Music" "No online playlist at $ONLINE_MUSIC_LIST"
    return 0
  fi

  local choice
  choice=$(printf '%s\n' "${!ONLINE_MUSIC[@]}" | sort -V | rofi -i -dmenu -config "$ROFI_CONFIG" -p "Delete station" 2>/dev/null) || return 0
  [[ -z "$choice" ]] && return 0

  local line lname tmp
  tmp="${ONLINE_MUSIC_LIST}.tmp"
  : >"$tmp"
  while IFS= read -r line || [[ -n "$line" ]]; do
    lname="${line%%|*}"
    [[ "$lname" == "$choice" ]] && continue
    printf '%s\n' "$line" >>"$tmp"
  done <"$ONLINE_MUSIC_LIST"
  mv "$tmp" "$ONLINE_MUSIC_LIST"
  notif low "Music" "Removed: $choice" 2500
}

# --- Shuffle a random online station ---
shuffle_online() {
  if ! load_online_music; then
    notif normal "Music" "No online playlist at $ONLINE_MUSIC_LIST"
    return 0
  fi

  local keys=("${!ONLINE_MUSIC[@]}")
  [[ ${#keys[@]} -eq 0 ]] && return 0
  local pick="${keys[$((RANDOM % ${#keys[@]}))]}"
  play_online_station "$pick"
}

# --- Online stations submenu ---
online_music_menu() {
  while true; do
    local choice
    choice=$(printf "󱝟 Select station\n󰐕 Add station\n󰩹 Delete station\n󰎈 Shuffle play\n Back" | rofi -i -dmenu -config "$ROFI_MENU_CONFIG" -p "Online Stations" 2>/dev/null) || return 0
    [[ -z "$choice" ]] && return 0

    case "$choice" in
    *"Select station"*) play_online_music ;;
    *"Add station"*) add_online_station ;;
    *"Delete station"*) delete_online_station ;;
    *"Shuffle"*) shuffle_online ;;
    *) return 0 ;;
    esac
  done
}

# --- Music archive submenu (/mnt/slave/Music) ---
music_archive_menu() {
  while true; do
    local choice selected_folder
    choice=$(printf "󱝟 Play all (recursive)\n󰎈 Shuffle play\n󰉋 Select subfolder\n Back" | rofi -i -dmenu -config "$ROFI_MENU_CONFIG" -p "Music Archive" 2>/dev/null) || return 0
    [[ -z "$choice" ]] && return 0

    case "$choice" in
    *"Shuffle"*)
      notif low "Shuffle Play" "Local music" 2500
      mpv --shuffle --loop-playlist --vid=no "$MUSIC_DIR" 2>/dev/null
      ;;
    *"Select subfolder"*)
      selected_folder=$(select_subfolder "$MUSIC_DIR")
      [[ -n "$selected_folder" ]] && play_local_music "$selected_folder" "$MUSIC_DIR"
      ;;
    *"Play all"*) play_local_music "$MUSIC_DIR" "$MUSIC_DIR" ;;
    *) return 0 ;;
    esac
  done
}

# --- Home music submenu (~/Music) ---
home_music_menu() {
  if [[ ! -d "$HOME_MUSIC_DIR" ]]; then
    notif normal "Music" "Directory not found: $HOME_MUSIC_DIR"
    return
  fi

  while true; do
    local choice selected_folder
    choice=$(printf " All audio (recursive)\n󰉋 Select subfolder\n Back" | rofi -i -dmenu -config "$ROFI_MENU_CONFIG" -p "Home Music" 2>/dev/null) || return 0
    [[ -z "$choice" ]] && return 0

    case "$choice" in
    *"All audio"*) play_local_music "$HOME_MUSIC_DIR" "$HOME_MUSIC_DIR" ;;
    *"Select subfolder"*)
      selected_folder=$(select_subfolder "$HOME_MUSIC_DIR")
      [[ -n "$selected_folder" ]] && play_local_music "$selected_folder" "$HOME_MUSIC_DIR"
      ;;
    *) return 0 ;;
    esac
  done
}

# --- Main menu ---
main_menu() {
  while true; do
    local choice
    choice=$(printf "󰁧 Play from Online Stations\n󱝟 Play from Music Archive\n󰋜 Play from Home Music" | rofi -dmenu -config "$ROFI_MENU_CONFIG" -p "Select music source" 2>/dev/null) || return 0
    [[ -z "$choice" ]] && return 0

    case "$choice" in
    *"Online Stations"*) online_music_menu ;;
    *"Music Archive"*) music_archive_menu ;;
    *"Home Music"*) home_music_menu ;;
    *) return 0 ;;
    esac
  done
}

# --- Kill existing mpv or launch menu ---
if pidof mpv >/dev/null 2>&1; then
  pkill mpv 2>/dev/null
  notif low "Music" "Stopped" 2000
else
  pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true
  main_menu
fi
