#!/usr/bin/env bash
# Wallust color extraction for the current wallpaper
# Resolves the current wallpaper via `awww query` (or an explicit argument,
# or the rofi symlink fallback), symlinks it for rofi, copies it for effects,
# and runs wallust palette generation.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# NOTE: since awww the daemon no longer caches images, so the current
# wallpaper is queried from the daemon instead of ~/.cache/swww/.
#
# Usage: WallustSwww.sh [wallpaper-path]

set -euo pipefail

# Hyprland does not source the login shell profile. Its PATH is the system
# default, so user-installed binaries (cargo's wallust) are invisible to
# keybind-spawned scripts. Extend PATH before any lookup.
export PATH="${HOME}/.cargo/bin:${HOME}/.local/bin:${PATH}"

# --- Configuration ---
ROFI_WALL="${HOME}/.config/rofi/.current_wallpaper"
EFFECTS_DIR="${HOME}/.config/wallpaper_effects"
# Absolute path of the untouched wallpaper. WallpaperEffects.sh needs it to tell
# a genuine original apart from a rendered artefact.
PRISTINE_FILE="${EFFECTS_DIR}/.wallpaper_source"

# --- Resolve the current wallpaper ---
wallpaper_path="${1:-}"

if [[ -z "$wallpaper_path" ]]; then
  # --- Get focused monitor (sway via SWAYSOCK, Hyprland fallback) ---
  current_monitor=$("$HOME/.local/lib/wl-focused-output" 2>/dev/null ||
    hyprctl monitors 2>/dev/null | awk '/^Monitor/{name=$2} /focused: yes/{print name}')
  wallpaper_path=$(awww query 2>/dev/null |
    awk -v mon="$current_monitor" '$0 ~ mon { sub(/.*currently displaying:[[:space:]]*(image:[[:space:]]*)?/, ""); print; exit }')
fi

# Fallback: the rofi symlink maintained by this same script
if [[ -z "$wallpaper_path" || ! -f "$wallpaper_path" ]]; then
  if [[ -L "$ROFI_WALL" ]]; then
    wallpaper_path="$(readlink -f "$ROFI_WALL")"
  fi
fi

if [[ -z "$wallpaper_path" || ! -f "$wallpaper_path" ]]; then
  echo "Could not resolve the current wallpaper" >&2
  exit 1
fi

# --- Classify the resolved image ---
# Anything inside the effects directory is a rendered artefact produced by
# WallpaperEffects.sh, never a pristine wallpaper. Sampling an artefact is legal
# (the palette follows what is on screen), but letting it overwrite the baseline
# is what used to make effects permanent and irreversible.
resolved_path="$(readlink -f "$wallpaper_path")"
is_artefact=0
[[ "$resolved_path" == "${EFFECTS_DIR}/.wallpaper_modified" ]] && is_artefact=1

mkdir -p "$EFFECTS_DIR"

# --- Symlink for rofi: follows whatever is actually displayed ---
ln -sf "$resolved_path" "$ROFI_WALL"

if [[ "$is_artefact" -eq 1 ]]; then
  # Self-heal the baseline from the recorded original instead of clobbering it.
  if [[ -f "$PRISTINE_FILE" ]]; then
    recorded="$(<"$PRISTINE_FILE")"
    if [[ -n "$recorded" && -f "$recorded" ]]; then
      cp -f "$recorded" "${EFFECTS_DIR}/.wallpaper_current" 2>/dev/null || true
    fi
  fi
else
  # --- Genuine wallpaper: promote it to the pristine baseline ---
  cp -f "$resolved_path" "${EFFECTS_DIR}/.wallpaper_current" 2>/dev/null || true
  printf '%s\n' "$resolved_path" > "$PRISTINE_FILE" 2>/dev/null || true
fi

# --- Run wallust (synchronously, so callers/UI refresh can wait on the new palette) ---
# Do not skip silently: a missing binary is exactly how a wallpaper change
# used to leave Hyprland and rofi on the previous palette.
if ! command -v wallust >/dev/null 2>&1; then
  echo "wallust not found in PATH; palette was not generated" >&2
  fyi -a Hyprland -u critical "Wallust" "wallust not found in PATH; palette was not generated." || true
  exit 1
fi

wallust run "$wallpaper_path" -s
