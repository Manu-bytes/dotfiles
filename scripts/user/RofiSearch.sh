#!/usr/bin/env bash
# Rofi web search
# Opens rofi for search query, launches browser with results.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: RofiSearch.sh

set -euo pipefail

# --- Configuration ---
ROFI_CONFIG="${HOME}/.config/rofi/config-search.rasi"
SEARCH_ENGINE="${SEARCH_ENGINE:-https://duckduckgo.com/search?q=}"
BROWSER="${BROWSER:-brave}"

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true

# --- Launch search ---
query=$(echo "" | rofi -dmenu -config "$ROFI_CONFIG" -p "Search:" 2>/dev/null) || exit 0
[[ -z "$query" ]] && exit 0

"$BROWSER" "${SEARCH_ENGINE}${query}" 2>/dev/null &
disown
