#!/usr/bin/env bash
# Dark/Light theme switcher
# Switches waybar, GTK, rofi, wallust and the wallpaper between dark and light modes.
# Inspired by JaKooLit (https://github.com/JaKooLit), rewritten by Manu-Bytes.
#
# Usage: DarkLight.sh

set -euo pipefail

# --- Configuration ---
# Core-script root: the sibling of this file's own directory (deployed
# <wm>/UserScripts -> <wm>/scripts; repo scripts/user -> scripts/core_hypr),
# then either deployed root for runs outside both layouts.
SCRIPTSDIR="${SCRIPTSDIR:-$(d="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"; for c in "$d/../scripts" "$d/../core_hypr" "$HOME/.config/sway/scripts" "$HOME/.config/hypr/scripts"; do p="$(CDPATH='' cd -- "$c" 2>/dev/null && pwd)" && [ -n "$p" ] && { printf %s "$p"; break; }; done)}"
WALL_BASE="${HOME}/Pictures/wallpapers/Dynamic-Wallpapers"
NOTIF_APP="Hyprland"
NOTIF_ICON="${NOTIF_ICON:-${HOME}/.config/swaync/images/bell.png}"
THEME_CACHE="${HOME}/.cache/.theme_mode"

# --- Notification helper: notif <urgency> <title> <message> [timeout_ms] ---
notif() {
  local urgency="${1:-low}" title="${2:-Notification}" msg="${3:-}" timeout="${4:-}"
  local args=(-a "$NOTIF_APP" -u "$urgency" -i "$NOTIF_ICON")
  if [[ -n "$timeout" ]]; then args+=(-t "$timeout"); fi
  fyi "${args[@]}" "$title" "$msg"
}

# --- Determine next mode ---
if [[ -f "$THEME_CACHE" ]] && [[ "$(cat "$THEME_CACHE")" == "Light" ]]; then
    next_mode="Dark"
    wallpaper_dir="${WALL_BASE}/Dark"
else
    next_mode="Light"
    wallpaper_dir="${WALL_BASE}/Light"
fi

# --- Apply wallust palette ---
wallust_config="${HOME}/.config/wallust/wallust.toml"
if [[ -f "$wallust_config" ]]; then
    if [[ "$next_mode" == "Dark" ]]; then
        sed -i 's/^palette = .*/palette = "dark16"/' "$wallust_config"
    else
        sed -i 's/^palette = .*/palette = "light16"/' "$wallust_config"
    fi
fi

# --- Apply waybar style ---
apply_waybar_style() {
    local theme="$1" styles_dir="${HOME}/.config/waybar/style" link="${HOME}/.config/waybar/style.css"
    local style_file
    style_file=$(find "$styles_dir" -maxdepth 1 -type f -regex ".*\\[${theme}\\].*\\.css$" 2>/dev/null | shuf -n 1)
    [[ -n "$style_file" ]] && ln -sf "$style_file" "$link"
}

# --- Apply GTK theme ---
apply_gtk_theme() {
    # XDG data dirs: themes/icons live in ~/.local/share, not ~/.themes/~/.icons
    # (the latter do not exist on this host, which left both lookups empty).
    local mode="$1" themes_dir="${HOME}/.local/share/themes" icons_dir="${HOME}/.local/share/icons"
    local color_setting="org.gnome.desktop.interface color-scheme"
    local theme_setting="org.gnome.desktop.interface gtk-theme"
    local icon_setting="org.gnome.desktop.interface icon-theme"

    if [[ "$mode" == "Light" ]]; then
        gsettings set "$color_setting" "prefer-light" 2>/dev/null || true
    else
        gsettings set "$color_setting" "prefer-dark" 2>/dev/null || true
    fi

    # GTK theme
    local keyword="*${mode}*"
    local theme
    theme=$(find "$themes_dir" -maxdepth 1 -type d -iname "$keyword" -print0 2>/dev/null | shuf -z -n 1 | xargs -0 basename 2>/dev/null) || true
    [[ -n "$theme" ]] && gsettings set "$theme_setting" "$theme" 2>/dev/null || true

    # Icon theme
    local icon
    icon=$(find "$icons_dir" -maxdepth 1 -type d -iname "$keyword" -print0 2>/dev/null | shuf -z -n 1 | xargs -0 basename 2>/dev/null) || true
    [[ -n "$icon" ]] && gsettings set "$icon_setting" "$icon" 2>/dev/null || true

    # QT5/QT6 icon theme. Guarded: an empty $icon must never be written —
    # qt5ct.conf/qt6ct.conf are deployed as symlinks into the repository, and
    # icon_theme= (blank) would clobber icon_theme=Papirus-Dark there.
    if [[ -n "$icon" ]]; then
        for qt_conf in "${HOME}/.config/qt5ct/qt5ct.conf" "${HOME}/.config/qt6ct/qt6ct.conf"; do
            if [[ -f "$qt_conf" ]]; then
                sed -i "s|^icon_theme=.*$|icon_theme=${icon}|" "$qt_conf"
            fi
        done
    fi
}

# --- Apply rofi background ---
apply_rofi_bg() {
    local rofi_wallust="${HOME}/.config/wallust/templates/colors-rofi.rasi"
    [[ ! -f "$rofi_wallust" ]] && return
    if [[ "$next_mode" == "Dark" ]]; then
        sed -i '24s/.*/background: rgba(0,0,0,0.7);/' "$rofi_wallust"
    else
        sed -i '24s/.*/background: rgba(255,255,255,0.9);/' "$rofi_wallust"
    fi
}

# --- Set wallpaper ---
apply_wallpaper() {
    pidof swaybg >/dev/null 2>&1 && pkill swaybg 2>/dev/null || true
    awww query >/dev/null 2>&1 || awww-daemon --format rgb &

    local wp
    wp=$(find "$wallpaper_dir" -type f \( -iname '*.jpg' -o -iname '*.png' \) -print0 2>/dev/null | shuf -z -n 1 | xargs -0 2>/dev/null)
    [[ -n "$wp" ]] && awww img "$wp" --transition-bezier .43,1.19,1,.4 --transition-fps 60 --transition-type grow --transition-pos 0.925,0.977 --transition-duration 2 --resize fit --filter Lanczos3 2>/dev/null
}

# --- Apply all theme changes ---
apply_waybar_style "$next_mode"
apply_gtk_theme "$next_mode"
apply_rofi_bg
apply_wallpaper

# --- Kill and refresh UI services ---
# swaync is left running: it is D-Bus activated and killing it loses history.
# The wallust hook below reloads its config and stylesheet in place.
for proc in waybar rofi ags swaybg; do
    pidof "$proc" >/dev/null 2>&1 && pkill "$proc" 2>/dev/null || true
done
sleep 0.3
if [[ -x "${SCRIPTSDIR}/WallustSwww.sh" ]]; then
  "${SCRIPTSDIR}/WallustSwww.sh"
fi
[[ -x "${SCRIPTSDIR}/Refresh.sh" ]] && "${SCRIPTSDIR}/Refresh.sh" --skip-wallust

# --- Save state and notify ---
echo "$next_mode" > "$THEME_CACHE"
notif low "Switching to" "$next_mode mode" 2500
