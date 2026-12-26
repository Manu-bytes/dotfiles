#!/usr/bin/env bash
# Refresh without restarting waybar
# Used by automatic wallpaper change scripts to refresh rofi/wallust
# without the overhead of restarting waybar.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# Usage: RefreshNoWaybar.sh

set -euo pipefail

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"

# --- Kill rofi if running ---
pidof rofi >/dev/null 2>&1 && pkill rofi 2>/dev/null || true

# --- Refresh wallust colors (foreground: hook reload must finish) ---
if [[ -x "${SCRIPTSDIR}/WallustSwww.sh" ]]; then
  "${SCRIPTSDIR}/WallustSwww.sh"
fi

exit 0
