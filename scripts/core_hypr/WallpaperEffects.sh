#!/usr/bin/env bash
# Wallpaper effects via ImageMagick + rofi
# Applies visual effects to the current wallpaper and refreshes the theme.
# Original concept: JaKooLit (https://github.com/JaKooLit)
#
# The pipeline keeps three distinct files apart:
#   .wallpaper_source   absolute path of the untouched original (single source of truth)
#   .wallpaper_current  a pristine copy of that original (the baseline)
#   .wallpaper_modified the rendered artefact actually displayed
# Every effect is rendered FROM the baseline, never from a previous artefact, so
# "No Effects" can always restore the original.
#
# Usage: WallpaperEffects.sh [effect-name]
#        Without an argument a rofi menu is shown; with one the effect is applied
#        non-interactively (usable from other scripts or keybinds).
# Binds: SUPER SHIFT W

set -euo pipefail

# Hyprland's session PATH excludes user-installed binaries (cargo, ~/.local/bin).
export PATH="${HOME}/.cargo/bin:${HOME}/.local/bin:${PATH}"

# --- Configuration ---
# Root = this file's own directory (deployed <wm>/scripts, or the repo
# core_hypr/ when run from a checkout) — no hard-coded compositor path.
SCRIPTSDIR="${SCRIPTSDIR:-$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
EFFECTS_DIR="${HOME}/.config/wallpaper_effects"
CURRENT_WALL="${EFFECTS_DIR}/.wallpaper_current"
OUTPUT_WALL="${EFFECTS_DIR}/.wallpaper_modified"
SOURCE_FILE="${EFFECTS_DIR}/.wallpaper_source"
ROFI_WALL="${HOME}/.config/rofi/.current_wallpaper"
ROFI_CONFIG="${HOME}/.config/rofi/config-wallpaper-effect.rasi"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/3e.svg}"

# --- Get focused monitor (sway via SWAYSOCK, Hyprland fallback) ---
focused_monitor=$("$HOME/.local/lib/wl-focused-output" 2>/dev/null ||
  hyprctl monitors 2>/dev/null | awk '/^Monitor/{name=$2} /focused: yes/{print name}')

# --- awww transition params ---
AWWW_PARAMS="--transition-fps 60 --transition-type wipe --transition-duration 2 --resize fit --filter Lanczos3"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Palette + UI refresh for the image currently on screen ---
# WallustSwww.sh owns palette generation and keeps the baseline/source in sync;
# Refresh.sh is told to skip it, otherwise the artefact would be re-derived from
# `awww query` and the pristine copy would be lost.
refresh_theme() {
  local displayed="$1"
  if [[ -x "${SCRIPTSDIR}/WallustSwww.sh" ]]; then
    "${SCRIPTSDIR}/WallustSwww.sh" "$displayed"
  fi
  if [[ -x "${SCRIPTSDIR}/Refresh.sh" ]]; then
    "${SCRIPTSDIR}/Refresh.sh" --skip-wallust
  fi
}

# --- Resolve the pristine baseline ---
# A rendered artefact must never become the input of the next filter. Candidates
# are tried in trust order and the first genuine file wins.
baseline=""
recorded_source=""
[[ -f "$SOURCE_FILE" ]] && recorded_source="$(<"$SOURCE_FILE")"

for candidate in "$recorded_source" "$(readlink -f "$ROFI_WALL" 2>/dev/null || true)" "$CURRENT_WALL"; do
  [[ -n "$candidate" && -f "$candidate" ]] || continue
  resolved="$(readlink -f "$candidate")"
  [[ "$resolved" == "$OUTPUT_WALL" ]] && continue
  baseline="$resolved"
  break
done

if [[ -z "$baseline" ]]; then
  notif critical "Error" "No unmodified wallpaper found in ${EFFECTS_DIR}"
  exit 1
fi

# Converge the recorded state so every later run sees the same baseline.
printf '%s\n' "$baseline" > "$SOURCE_FILE" 2>/dev/null || true
[[ "$baseline" == "$CURRENT_WALL" ]] || cp -f "$baseline" "$CURRENT_WALL" 2>/dev/null || true

# --- Apply effect (safe, no eval) ---
apply_effect() {
  local effect="$1"
  case "$effect" in
  "No Effects")
    # Restore the untouched original and re-point both artefacts at it.
    cp -f "$baseline" "$OUTPUT_WALL" 2>/dev/null || true
    if ! awww img -o "$focused_monitor" "$baseline" $AWWW_PARAMS 2>/dev/null; then
      notif critical "Error" "Failed to restore the original wallpaper"
      return 1
    fi
    refresh_theme "$baseline"
    notif low "Wallpaper" "Effects removed" 2500
    return 0
    ;;
  "Black & White")
    magick "$baseline" -colorspace gray -sigmoidal-contrast 10,40% "$OUTPUT_WALL" || return 1
    ;;
  "Blurred")
    magick "$baseline" -blur 0x10 "$OUTPUT_WALL" || return 1
    ;;
  "Charcoal")
    magick "$baseline" -charcoal 0x5 "$OUTPUT_WALL" || return 1
    ;;
  "Edge Detect")
    magick "$baseline" -edge 1 "$OUTPUT_WALL" || return 1
    ;;
  "Emboss")
    magick "$baseline" -emboss 0x5 "$OUTPUT_WALL" || return 1
    ;;
  "Negate")
    magick "$baseline" -negate "$OUTPUT_WALL" || return 1
    ;;
  "Oil Paint")
    magick "$baseline" -paint 4 "$OUTPUT_WALL" || return 1
    ;;
  "Posterize")
    magick "$baseline" -posterize 4 "$OUTPUT_WALL" || return 1
    ;;
  "Polaroid")
    magick "$baseline" -polaroid 0 "$OUTPUT_WALL" || return 1
    ;;
  "Sepia Tone")
    magick "$baseline" -sepia-tone 65% "$OUTPUT_WALL" || return 1
    ;;
  "Solarize")
    magick "$baseline" -solarize 80% "$OUTPUT_WALL" || return 1
    ;;
  "Sharpen")
    magick "$baseline" -sharpen 0x5 "$OUTPUT_WALL" || return 1
    ;;
  "Vignette")
    magick "$baseline" -vignette 0x5 "$OUTPUT_WALL" || return 1
    ;;
  "Zoomed")
    magick "$baseline" -gravity Center -extent 1:1 "$OUTPUT_WALL" || return 1
    ;;
  *)
    notif critical "Error" "Unknown effect: $effect"
    return 1
    ;;
  esac

  # Rendered successfully: display it and re-theme from the artefact on screen.
  if ! awww img -o "$focused_monitor" "$OUTPUT_WALL" $AWWW_PARAMS 2>/dev/null; then
    notif critical "Error" "Failed to display the rendered wallpaper"
    return 1
  fi
  refresh_theme "$OUTPUT_WALL"
  notif low "$effect" "Effect applied" 2500
}

# --- Menu ---
effects=(
  "No Effects"
  "Black & White"
  "Blurred"
  "Charcoal"
  "Edge Detect"
  "Emboss"
  "Negate"
  "Oil Paint"
  "Posterize"
  "Polaroid"
  "Sepia Tone"
  "Solarize"
  "Sharpen"
  "Vignette"
  "Zoomed"
)

choice="${1:-}"

if [[ -z "$choice" ]]; then
  # --- Kill rofi if running ---
  pidof rofi >/dev/null 2>&1 && pkill rofi || true

  choice=$(printf '%s\n' "${effects[@]}" | sort | rofi -dmenu -p "Effect:" -config "$ROFI_CONFIG" 2>/dev/null) || exit 0
fi

if [[ -n "${choice//[[:space:]]/}" ]]; then
  apply_effect "$choice"
fi
