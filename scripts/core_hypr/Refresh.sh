#!/usr/bin/env bash
# Full refresh (waybar + rofi + wallust)
# Kills and relaunches UI services to apply theme changes.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# NOTE: swaync is deliberately NOT killed. It is a D-Bus activated daemon and
# killing it drops the notification history; the wallust [hooks] entry reloads
# its config and stylesheet in place instead.
#
# Usage: Refresh.sh [--skip-wallust]

set -euo pipefail

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"

# --- Regenerate colours FIRST so the relaunched UI picks up the new palette ---
# (also triggers hyprctl reload + swaync reload through the wallust [hooks])
# Callers that already ran WallustSwww.sh pass --skip-wallust.
if [[ "${1:-}" != "--skip-wallust" ]]; then
  [[ -x "${SCRIPTSDIR}/WallustSwww.sh" ]] && "${SCRIPTSDIR}/WallustSwww.sh"
fi

# --- Kill running UI processes (swaync excluded, see NOTE above) ---
for proc in rofi; do
  if pidof "$proc" >/dev/null 2>&1; then
    pkill "$proc" 2>/dev/null || true
  fi
done

sleep 0.5

# --- Reload swaync in place (covers a refresh with no palette regeneration) ---
swaync-client -R -rs >/dev/null 2>&1 || true

# --- Prevenir congelamiento del módulo en Waybar ---
# Mata el proceso de suscripción para que Waybar genere uno nuevo al recargar
pkill -f "swaync-client -swb" || true

# --- Reload waybar in place ---
if pidof waybar >/dev/null 2>&1; then
  pkill -SIGUSR2 waybar
fi

exit 0
