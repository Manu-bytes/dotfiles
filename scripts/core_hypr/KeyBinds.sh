#!/usr/bin/env bash
# Dynamic keybind browser via rofi (sub-modes)
# Extracts keybinds from the Hyprland Lua configuration and offers field-scoped
# browsing in rofi: all / by key / by modifier, plus a toggleable description
# column. No terminal or extra dependency required.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: KeyBinds.sh
# Binds: SUPER SHIFT K
#        Inside rofi: Ctrl+1 All · Ctrl+2 By key · Ctrl+3 By modifier · Ctrl+4 Description

set -euo pipefail

# --- Configuration ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROFI_CONFIG="${ROFI_CONFIG:-$HOME/.config/rofi/config-keybinds.rasi}"
HYPR_USERCONFIG="${HYPR_USERCONFIG:-$HOME/.config/hypr/UserConfig}"
DUMPER="$SCRIPT_DIR/keybinds_dump.lua"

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
if [[ -z "$LUA_BIN" ]]; then
  notif critical "Keybinds" "No Lua interpreter found"
  exit 1
fi

# --- Extract keybinds (TSV: key <TAB> modifiers <TAB> command <TAB> description) ---
if ! binds=$("$LUA_BIN" "$DUMPER" "$HYPR_USERCONFIG" 2>/dev/null); then
  notif critical "Keybinds" "Failed to parse Lua keybinds"
  exit 1
fi
if [[ -z "$binds" ]]; then
  notif critical "Keybinds" "No keybinds found"
  exit 1
fi

# --- Filter rows by mode --------------------------------------------------
# rows_for <all|key|mod> <pick>
rows_for() {
  local mode="$1" pick="${2:-}"
  {
    case "$mode" in
      key)
        printf '%s\n' "$binds" | awk -F'\t' -v k="$pick" '$1 == k'
        ;;
      mod)
        printf '%s\n' "$binds" | awk -F'\t' -v want="$pick" '
          {
            hit = (want == "(none)" && $2 == "")
            n = split($2, parts, " \\+ ")
            for (i = 1; i <= n; i++) if (parts[i] == want) hit = 1
            if (hit) print
          }'
        ;;
      *)
        printf '%s\n' "$binds"
        ;;
    esac
  } | sort -t$'\t' -k2,2 -k1,1
}

# --- Pretty-print rows (drop or show the description column) ---------------
# display_rows <0|1>
display_rows() {
  local show="$1"
  awk -F'\t' -v show="$show" '
    {
      key = $1
      mods = ($2 == "" ? "-" : $2)
      cmd = $3
      desc = $4
      if (length(cmd) > 52) cmd = substr(cmd, 1, 49) "..."
      if (show == "1" && desc != "")
        printf "%-21s | %-20s | %-52s | %s\n", key, mods, cmd, desc
      else
        printf "%-21s | %-20s | %s\n", key, mods, cmd
    }'
}

# --- Distinct modifier tokens (plus an explicit "(none)" bucket) -----------
modifier_tokens() {
  printf '%s\n' "$binds" | awk -F'\t' '
    { n = split($2, parts, " \\+ "); for (i = 1; i <= n; i++) print parts[i] }' | sort -u
  if printf '%s\n' "$binds" | awk -F'\t' '$2 == "" { found = 1 } END { exit !found }'; then
    printf '%s\n' "(none)"
  fi
}

# --- Debug/CI render (no rofi): --render <mode> [pick] [desc] ---------------
if [[ "${1:-}" == "--render" ]]; then
  rows_for "${2:-all}" "${3:-}" | display_rows "${4:-0}"
  exit 0
fi

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi

# --- Interactive sub-mode loop --------------------------------------------
mode="all"
pick=""
desc_flag="0"
prompt=""

while true; do
  # Resolve a pending picker for the "by key" / "by modifier" modes
  if [[ "$mode" == "key" && -z "$pick" ]]; then
    if pick=$(printf '%s\n' "$binds" | awk -F'\t' '{print $1}' | sort -u |
      rofi -dmenu -i -p "Keybinds · pick key" -config "$ROFI_CONFIG" 2>/dev/null); then
      if [[ -z "$pick" ]]; then mode="all"; continue; fi
    else
      mode="all"; pick=""; continue
    fi
  fi

  if [[ "$mode" == "mod" && -z "$pick" ]]; then
    if pick=$(modifier_tokens |
      rofi -dmenu -i -p "Keybinds · pick modifier" -config "$ROFI_CONFIG" 2>/dev/null); then
      if [[ -z "$pick" ]]; then mode="all"; continue; fi
    else
      mode="all"; pick=""; continue
    fi
  fi

  # Compose the prompt reflecting the active view
  case "$mode" in
    key) prompt="Keybinds · key=${pick}" ;;
    mod) prompt="Keybinds · mod=${pick}" ;;
    *)   prompt="Keybinds · all" ;;
  esac
  if [[ "$desc_flag" == "1" ]]; then prompt+=" · desc:on"; else prompt+=" · desc:off"; fi

  # Render and select
  if rows_for "$mode" "$pick" | display_rows "$desc_flag" |
    rofi -dmenu -i -p "$prompt" \
      -kb-custom-1 "Control+1" \
      -kb-custom-2 "Control+2" \
      -kb-custom-3 "Control+3" \
      -kb-custom-4 "Control+4" \
      -config "$ROFI_CONFIG" 2>/dev/null; then
    rc=0
  else
    rc=$?
  fi

  case "$rc" in
    10) mode="all"; pick="" ;;   # Ctrl+1
    11) mode="key"; pick="" ;;   # Ctrl+2
    12) mode="mod"; pick="" ;;   # Ctrl+3
    13)                          # Ctrl+4
      if [[ "$desc_flag" == "1" ]]; then desc_flag="0"; else desc_flag="1"; fi
      ;;
    *)  exit 0 ;;                # Enter / Escape
  esac
done
