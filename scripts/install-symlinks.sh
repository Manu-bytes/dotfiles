#!/bin/env bash
# install-symlinks.sh
#
# Deploy dotfiles scripts and configuration to their destinations.
#
# Modes:
#   dev  — create symbolic links (repository edits apply live; for testing)
#   prod — copy files into the destination directories (self-contained)
#
# Mapping:
#   scripts/core_hypr          -> ~/.config/sway|hypr/scripts    (directory, per WM_SETUP; both pairs under `both`)
#   scripts/user               -> ~/.config/sway|hypr/UserScripts (directory, same rule)
#   scripts/system/*           -> ~/.local/bin/                  (per file, .sh stripped; CLI)
#   scripts/bin/*              -> ~/.local/bin/                  (per file, .sh stripped; CLI)
#   scripts/lib/*              -> ~/.local/lib/                  (per file, .sh stripped; invoked by programs)
#   scripts/core_hypr/screensaver-cmatrix.sh -> ~/.local/bin/screensaver-cmatrix (file, .sh stripped)
#   hypr/animations            -> ~/.config/hypr/animations      (directory)
#   hypr/hyprlock.conf         -> ~/.config/hypr/hyprlock.conf   (file)
#   hypr/hyprland.lua          -> ~/.config/hypr/hyprland.lua    (file)
#   hypr/hypridle.conf         -> ~/.config/hypr/hypridle.conf   (file)
#   sway                       -> ~/.config/sway                 (directory, WM_SETUP=sway|both)
#   sway/swaylock.conf         -> ~/.config/swaylock/config      (file, WM_SETUP=sway|both)
#   sway/session               -> ~/.local/bin/sway-session      (file, WM_SETUP=sway|both)
#   rofi                       -> ~/.config/rofi                 (directory)
#   wallust                    -> ~/.config/wallust              (directory)
#   swaync                     -> ~/.config/swaync               (directory)
#   waybar                     -> ~/.config/waybar               (directory)
#   xkb                        -> ~/.config/xkb                  (directory)
#   wireplumber                -> ~/.config/wireplumber          (directory)
#   sounds/electrodesktop      -> ~/.local/share/sounds/electrodesktop (directory)
#   scripts/system/systemd-units -> ~/.config/systemd/user       (units, copied + daemon-reload)
#   .SettingsAudio             -> ~/.SettingsAudio               (directory, CARLA_51_SETUP=yes)
#   zsh/.zshrc                 -> ~/.zshrc                       (file)
#   zsh/alias.zsh              -> ~/.config/zsh/alias.zsh        (file)
#   zsh/manpages.zsh           -> ~/.config/zsh/manpages.zsh     (file)
#   zsh/p10k.zsh               -> ~/.p10k.zsh                    (file)
#   zsh/fzf.zsh                -> ~/.fzf.zsh                     (file)
#   zsh/powerlevel10k          -> ~/.config/powerlevel10k        (directory)
#   zsh/plugins                -> ~/.local/share/zsh/plugins     (directory)
#
# Existing real directories are backed up (.backup.<timestamp>) before being
# replaced. Existing symlinks are simply replaced. Mode can also be supplied
# non-interactively via the MODE environment variable (MODE=dev|prod).
#
# Compositor: the installer asks which configuration to deploy — [1] hyprland
# (default), [2] sway, [3] both. Under WM_SETUP=sway NOTHING lands in
# ~/.config/hypr: hyprland-only files (hypr/animations, hypr/hyprland.lua,
# hypr/hyprlock.conf, hypr/hypridle.conf), the hypr script roots, the
# hyprland session units and the wallust Hyprland hooks are all skipped, and
# previously deployed roots/generated outputs are retired. Script roots land
# per compositor — ~/.config/sway/{scripts,UserScripts} under sway,
# ~/.config/hypr/{scripts,UserScripts} under hyprland (both pairs under
# `both`) — and the session startup publishes DOTFILES_SCRIPTS /
# DOTFILES_USERSCRIPTS to the user manager for waybar and swaync, whose
# configs are shared between both WMs. The sway tree is skipped under
# WM_SETUP=hyprland; the rest (waybar, rofi, wallust, systemd units, …)
# deploys in every mode. Deployed units carry only the selected compositor's
# WantedBy (the tracked source keeps both lines, rewritten per copy). Drive
# without interaction via
# WM_SETUP=hyprland|sway|both.
#
# Audio: the Carla 5.1 stack (pipewire-virtual-sink.service,
# carla-backend.service and ~/.SettingsAudio) deploys only with
# CARLA_51_SETUP=yes — PipeWire's own per-hardware profiles and default
# channel mixing cover basic playback without it. On decline the two unit
# files are removed on re-runs so stale copies cannot keep serving an
# already-enabled symlink. Drive without interaction via
# CARLA_51_SETUP=yes|no (prompt default: Enter = yes).
#
# Video output: manual from the TTY — sway/conf.d/10-output.conf
# ships the commented default block; copy it to the gitignored
# sway/conf.d/90-host-output.conf (included last, wins per output) or
# edit the tracked file directly and keep host values out of git.
#
# Requirements: before deploying, the installer validates the binaries the
# selected configuration needs (tiers: compositor, session core, scripts),
# offers ONE batched `pacman -S --needed` install for everything missing
# (packages pacman does not know are printed as a manual/AUR bucket) and
# derives DEPLOY_SWAY/DEPLOY_HYPR plus the GATE_* switches from the result.
# A missing compositor drops its whole configuration (aborting when no
# selected compositor is available); a missing core binary skips its config
# directory and units; script tools are only reported. The batch prompt
# reads stdin like the other prompts.
#
# Host prerequisites (post-deploy, never fatal):
#   Waybar's keyboard-state module reads /dev/input/event*, which is owned by
#   group 'input'. The installer detects whether the current session user is a
#   member and, if not, offers to run `sudo usermod -a -G input $USER`. The
#   prompt can be driven without interaction via INPUT_GROUP_SETUP=yes|no.
#
#   libcanberra resolves the vendored electrodesktop sound ids only while that
#   GSettings theme is active, so the installer sets
#   org.gnome.desktop.sound theme-name. Also never fatal: without gsettings or
#   a reachable D-Bus session it only prints the command to run manually.
#
#   GTK4/libadwaita select their light/dark variant from
#   org.gnome.desktop.interface color-scheme (their prefers-color-scheme media
#   query), not from gtk-application-prefer-dark-theme in settings.ini, which
#   those toolkits ignore. The installer prompts dark|light and mirrors the
#   answer into ~/.cache/.theme_mode so DarkLight.sh starts toggling from the
#   installed side. Drive without interaction via COLOR_SCHEME_SETUP=dark|light|no.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$DOTFILES_DIR/scripts"
TS="$(date +%Y%m%d-%H%M%S-%N)"

echo "Dotfiles directory: $DOTFILES_DIR"
echo

# --- Mode selection ---
MODE="${MODE:-}"
if [ -z "$MODE" ]; then
  echo "Deployment mode:"
  echo "  [1] dev  — symbolic links (repository edits apply live)"
  echo "  [2] prod — copy files into the destinations"
  printf "Select [1/2]: "
  read -r choice || true
  case "${choice:-}" in
  1 | dev | d) MODE="dev" ;;
  2 | prod | p) MODE="prod" ;;
  *)
    echo "Invalid selection: '${choice:-}'" >&2
    exit 1
    ;;
  esac
fi

case "$MODE" in
dev | prod) ;;
*)
  echo "Invalid MODE: '$MODE' (expected dev or prod)" >&2
  exit 1
  ;;
esac

echo "→ Mode: $MODE"
echo

# --- Compositor selection ---
WM_SETUP="${WM_SETUP:-}"
if [ -z "$WM_SETUP" ]; then
  echo "Compositor configuration:"
  echo "  [1] hyprland — Hyprland Lua config (default)"
  echo "  [2] sway     — Sway case (migratable subset of the Hyprland setup)"
  echo "  [3] both     — deploy the Hyprland and the Sway configuration"
  printf "Select [1/2/3]: "
  read -r wm || true
  case "${wm:-}" in
  1 | hyprland | h | "") WM_SETUP="hyprland" ;;
  2 | sway | s) WM_SETUP="sway" ;;
  3 | both | b) WM_SETUP="both" ;;
  *)
    echo "Invalid selection: '${wm:-}'" >&2
    exit 1
    ;;
  esac
fi

case "$WM_SETUP" in
hyprland | sway | both) ;;
*)
  echo "Invalid WM_SETUP: '$WM_SETUP' (expected hyprland, sway or both)" >&2
  exit 1
  ;;
esac

echo "→ Compositor: $WM_SETUP"
echo

# --- Carla 5.1 audio stack ---
CARLA_51_SETUP="${CARLA_51_SETUP:-prompt}"
if [ "$CARLA_51_SETUP" = "prompt" ]; then
  printf "• Carla 5.1 audio stack (optional, custom sink + LSP chain) [Y/n]: "
  read -r carla || true
  case "${carla:-}" in
  "" | y | Y | yes | YES) CARLA_51_SETUP="yes" ;;
  n | N | no | NO) CARLA_51_SETUP="no" ;;
  *)
    echo "Invalid selection: '${carla:-}'" >&2
    exit 1
    ;;
  esac
fi

case "$CARLA_51_SETUP" in
yes | no) ;;
*)
  echo "Invalid CARLA_51_SETUP: '$CARLA_51_SETUP' (expected yes or no)" >&2
  exit 1
  ;;
esac

echo "→ Carla 5.1 stack: $CARLA_51_SETUP"
echo

# --- Helpers ---
backup() {
  # Back up an existing real path (symlinks are replaced, not backed up).
  local path="$1"
  if [ ! -e "$path" ] || [ -L "$path" ]; then
    return 0
  fi
  local bak="${path}.backup.${TS}"
  echo "  backup: $path -> $bak"
  mv "$path" "$bak"
}

deploy_dir() {
  # deploy_dir <src_dir> <dest_dir>
  local src="$1" dst="$2"
  echo "• $dst"

  if [ ! -d "$src" ]; then
    echo "  skip: source not found ($src)"
    return 0
  fi

  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ]; then
    rm -f "$dst"
  else
    backup "$dst"
  fi

  if [ "$MODE" = "dev" ]; then
    ln -sfn "$src" "$dst"
    echo "  linked -> $src"
  else
    mkdir -p "$dst"
    cp -a "$src/." "$dst/"
    echo "  copied <- $src"
  fi
}

deploy_dir_entries() {
  # deploy_dir_entries <src_dir> <dest_dir> — merge each top-level entry of
  # <src_dir> into a REAL <dest_dir> instead of swapping the directory
  # wholesale. ~/.config/sway needs this: the directory also hosts the
  # per-compositor script roots (scripts, UserScripts), so a whole-directory
  # swap would back up the roots just deployed — and in dev mode the
  # whole-dir symlink would make later root writes resolve INTO the
  # repository (repo/sway/scripts). A stale whole-dir symlink from an older
  # deploy is replaced by the real directory.
  local src="$1" dst="$2" entry name
  echo "• $dst  (entries, merge)"

  if [ ! -d "$src" ]; then
    echo "  skip: source not found ($src)"
    return 0
  fi

  if [ -L "$dst" ]; then
    rm -f "$dst"
    echo "  replaced stale whole-dir symlink"
  fi
  mkdir -p "$dst"

  shopt -s nullglob
  for entry in "$src"/*; do
    name="$(basename "$entry")"
    [ "$name" = ".gitkeep" ] && continue
    if [ -L "$dst/$name" ]; then
      rm -f "$dst/$name"
    elif [ -e "$dst/$name" ]; then
      backup "$dst/$name"
    fi
    if [ "$MODE" = "dev" ]; then
      ln -sfn "$entry" "$dst/$name"
      echo "  linked -> $dst/$name"
    else
      cp -a "$entry" "$dst/$name"
      echo "  copied -> $dst/$name"
    fi
  done
  shopt -u nullglob
}

deploy_files() {
  # deploy_files <src_dir> <dest_dir> [skip_name ...]   (one entry per file;
  # skip entries match the source file name, .sh suffix included)
  local src="$1" dst="$2"
  shift 2
  local f name excluded match
  echo "• $dst  (per file)"

  if [ ! -d "$src" ]; then
    echo "  skip: source not found ($src)"
    return 0
  fi

  mkdir -p "$dst"
  shopt -s nullglob
  for f in "$src"/*; do
    name="$(basename "$f")"
    match=""
    for excluded in "$@"; do
      if [ "$name" = "$excluded" ]; then
        match=1
        break
      fi
    done
    if [ -n "$match" ]; then
      echo "  skip: $name (declined)"
      continue
    fi
    [ "$name" = ".gitkeep" ] && continue
    # Directories are never exposed as commands (e.g. systemd-units/).
    [ -d "$f" ] && continue
    # Deployed without the .sh suffix: the extension marks a source file, not
    # an executable (e.g. carla-virtual-5.1-sink.sh -> carla-virtual-5.1-sink).
    name="${name%.sh}"
    # Drop a stale symlink from a previous dev deployment before (re)writing.
    if [ -L "$dst/$name" ]; then
      rm -f "$dst/$name"
    fi
    # A real file at the destination is user state: back it up, do not clobber.
    backup "$dst/$name"
    if [ "$MODE" = "dev" ]; then
      ln -sfn "$f" "$dst/$name"
      echo "  linked -> $dst/$name"
    else
      cp -a "$f" "$dst/$name"
      echo "  copied -> $dst/$name"
    fi
  done
  shopt -u nullglob
}

deploy_units() {
  # deploy_units <src_dir> <dest_dir> [skip ...] — unit fragments are
  # copied, never symlinked: the user manager must keep resolving them if the
  # repo moves or is checked out elsewhere. Skip entries match the path
  # relative to <src_dir> at any depth (e.g. waybar.service.d/10-pipewire.conf)
  # or a top-level name; one directory level (drop-in dirs) is walked.
  # Non-fatal if no user bus is reachable.
  local src="$1" dst="$2"
  shift 2
  echo "• $dst  (units, copy)"

  if [ ! -d "$src" ]; then
    echo "  skip: source not found ($src)"
    return 0
  fi

  mkdir -p "$dst"
  local item rel name sub subrel excluded match
  for item in "$src"/*; do
    rel="${item#"$src"/}"
    name="$(basename "$item")"
    match=""
    for excluded in "$@"; do
      if [ "$rel" = "$excluded" ] || [ "$name" = "$excluded" ]; then
        match=1
        break
      fi
    done
    if [ -n "$match" ]; then
      echo "  skip: $rel (declined)"
      continue
    fi
    if [ -d "$item" ]; then
      mkdir -p "$dst/$rel"
      for sub in "$item"/*; do
        [ -e "$sub" ] || continue
        subrel="${sub#"$src"/}"
        match=""
        for excluded in "$@"; do
          if [ "$subrel" = "$excluded" ] || [ "$(basename "$sub")" = "$excluded" ]; then
            match=1
            break
          fi
        done
        if [ -n "$match" ]; then
          echo "  skip: $subrel (declined)"
          continue
        fi
        backup "$dst/$rel/$(basename "$sub")"
        cp -a "$sub" "$dst/$rel/"
      done
      rmdir "$dst/$rel" 2>/dev/null || true
    else
      backup "$dst/$name"
      cp -a "$item" "$dst/"
    fi
  done
  echo "  copied <- $src"

  if command -v systemctl >/dev/null 2>&1 && systemctl --user daemon-reload >/dev/null 2>&1; then
    echo "  daemon-reload ok"
  else
    echo "  warn: systemctl --user daemon-reload unavailable (skipped)"
  fi
}

deploy_file() {
  # deploy_file <src_file> <dest_file>
  local src="$1" dst="$2"
  echo "• $dst"

  if [ ! -e "$src" ]; then
    echo "  skip: source not found ($src)"
    return 0
  fi

  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ]; then
    rm -f "$dst"
  else
    backup "$dst"
  fi

  if [ "$MODE" = "dev" ]; then
    ln -sfn "$src" "$dst"
    echo "  linked -> $src"
  else
    cp -a "$src" "$dst"
    echo "  copied <- $src"
  fi
}

ensure_input_group() {
  # Waybar's keyboard-state module needs read access to /dev/input/event*,
  # which is root:input with mode 0660. Group membership is resolved when the
  # session starts, so a reboot or a full re-login is required afterwards.
  local target_user="${USER:-$(id -un)}" answer=""

  if id -nG "$target_user" 2>/dev/null | tr ' ' '\n' | grep -qx "input"; then
    echo "• input group: '$target_user' already belongs to it."
    return 0
  fi

  echo "• input group: '$target_user' does not belong to it."
  echo "  Needed by Waybar's keyboard-state module (reads /dev/input/event*)."
  echo "  Command: sudo usermod -a -G input $target_user"

  case "${INPUT_GROUP_SETUP:-prompt}" in
  no)
    echo "  skipped (INPUT_GROUP_SETUP=no)."
    return 0
    ;;
  yes) answer="y" ;;
  *)
    printf "  Run it now? [y/N]: "
    read -r answer || true
    ;;
  esac

  case "${answer:-}" in
  [Yy] | [Yy][Ee][Ss]) ;;
  *)
    echo "  declined; run the command manually when needed."
    return 0
    ;;
  esac

  if ! command -v usermod >/dev/null 2>&1; then
    echo "  usermod not found; command must be applied manually." >&2
    return 0
  fi

  if sudo usermod -a -G input "$target_user"; then
    echo "  granted. Log out and back in (or reboot) before starting Waybar."
  else
    echo "  not applied: sudo was cancelled or denied. Run it manually." >&2
  fi
  return 0
}

ensure_sound_theme() {
  # libcanberra resolves the vendored electrodesktop ids (played by
  # ~/.local/lib/swaync-sound) only while that theme is the active one, and
  # the theme name lives in GSettings/dconf — not in a file we deploy.
  if ! command -v gsettings >/dev/null 2>&1; then
    echo "• sound theme: gsettings not found."
    echo "  run manually: gsettings set org.gnome.desktop.sound theme-name 'electrodesktop'"
    return 0
  fi

  local current
  current="$(gsettings get org.gnome.desktop.sound theme-name 2>/dev/null || true)"
  if [ "$current" = "'electrodesktop'" ]; then
    echo "• sound theme: 'electrodesktop' already active."
    return 0
  fi

  if gsettings set org.gnome.desktop.sound theme-name 'electrodesktop' 2>/dev/null; then
    echo "• sound theme: ${current:-unset} -> 'electrodesktop'"
  else
    echo "• sound theme: could not be changed (no D-Bus session?)." >&2
    echo "  run manually: gsettings set org.gnome.desktop.sound theme-name 'electrodesktop'" >&2
  fi
}

ensure_color_scheme() {
  # GTK4/libadwaita resolve their light/dark variant from
  # org.gnome.desktop.interface color-scheme (the prefers-color-scheme media
  # query), not from gtk-application-prefer-dark-theme in settings.ini, which
  # those toolkits ignore. The chosen side is also mirrored into
  # ~/.cache/.theme_mode so DarkLight.sh starts toggling from the installed
  # base instead of an arbitrary one. Never fatal: without gsettings or a
  # reachable D-Bus session the command to run manually is printed instead.
  local choice="" value="" mode_cache="" answer="" current=""

  case "${COLOR_SCHEME_SETUP:-prompt}" in
  no)
    echo "• color scheme: skipped (COLOR_SCHEME_SETUP=no)."
    return 0
    ;;
  dark | light)
    choice="$COLOR_SCHEME_SETUP"
    ;;
  prompt)
    echo "GTK color scheme:"
    echo "  [1] dark  — prefer-dark (default)"
    echo "  [2] light — prefer-light"
    printf "Select [1/2]: "
    if ! read -r answer; then
      echo
      echo "  skipped (non-interactive shell)."
      return 0
    fi
    case "${answer:-}" in
    "" | 1 | dark | d) choice="dark" ;;
    2 | light | l) choice="light" ;;
    *)
      echo "  invalid selection: '${answer}' (skipped)."
      return 0
      ;;
    esac
    ;;
  *)
    echo "• color scheme: invalid COLOR_SCHEME_SETUP='${COLOR_SCHEME_SETUP}' (expected dark|light|no)." >&2
    return 0
    ;;
  esac

  if [ "$choice" = "light" ]; then
    value="prefer-light"
    mode_cache="Light"
  else
    value="prefer-dark"
    mode_cache="Dark"
  fi

  if ! command -v gsettings >/dev/null 2>&1; then
    echo "• color scheme: gsettings not found."
    echo "  run manually: gsettings set org.gnome.desktop.interface color-scheme '$value'"
    return 0
  fi

  current="$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null || true)"
  if [ "$current" = "'$value'" ]; then
    echo "• color scheme: '$value' already active."
  elif gsettings set org.gnome.desktop.interface color-scheme "$value" 2>/dev/null; then
    echo "• color scheme: ${current:-unset} -> '$value'"
  else
    echo "• color scheme: could not be changed (no D-Bus session?)." >&2
    echo "  run manually: gsettings set org.gnome.desktop.interface color-scheme '$value'" >&2
    return 0
  fi

  # Seed the DarkLight.sh toggle cache only after the value actually landed,
  # so the cache never claims a mode the session is not in.
  mkdir -p "${HOME}/.cache"
  printf '%s\n' "$mode_cache" >"${HOME}/.cache/.theme_mode"
  echo "• color scheme: ~/.cache/.theme_mode -> ${mode_cache} (DarkLight.sh toggle base)"
}

ensure_gtk4_theme_links() {
  # libadwaita (GTK4) ignores settings.ini for stylesheets: the active theme's
  # gtk-4.0 files must be symlinked directly into ~/.config/gtk-4.0/. The links
  # follow the installed theme (host state, gitignored), so they are recreated
  # here instead of being committed — same class as rofi/.current_wallpaper.
  local theme="Catppuccin-BL-MB-Dark-Macchiato"
  local src_dir="${HOME}/.local/share/themes/${theme}/gtk-4.0"
  local dst_dir="${HOME}/.config/gtk-4.0"
  local f

  if [ ! -d "$src_dir" ]; then
    echo "• gtk-4.0 theme links: skipped ('${theme}' not installed in ~/.local/share/themes)"
    return 0
  fi

  mkdir -p "$dst_dir"
  for f in gtk.css gtk-dark.css assets; do
    if [ -e "${src_dir}/${f}" ]; then
      ln -sfn "${src_dir}/${f}" "${dst_dir}/${f}"
    fi
  done
  echo "• gtk-4.0 theme links -> ${theme}"
}

ensure_cava_theme() {
  # cava exits when the configured theme file is missing, and themes/wallust
  # only exists after the first wallust run. Seed it from the tracked fallback
  # so cava works on a fresh clone; the next wallpaper change overwrites the
  # copy with the generated palette (the target is gitignored).
  local themes_dir="${HOME}/.config/cava/themes"
  local target="${themes_dir}/wallust"
  local fallback="$DOTFILES_DIR/cava/themes/fallback-dark"

  if [ -f "$target" ]; then
    echo "• cava theme: already present."
    return 0
  fi
  if [ ! -d "$themes_dir" ] || [ ! -f "$fallback" ]; then
    echo "• cava theme: skipped (cava not deployed or fallback missing)."
    return 0
  fi
  cp "$fallback" "$target"
  echo "• cava theme: seeded from themes/fallback-dark (wallust replaces it)."
}

ensure_notes_dir() {
  # The notes vault path and workspace name are machine state: obsidian.nvim
  # and markdown-preview resolve them through lua/user-notes.lua (gitignored,
  # never committed), so no personal path or name is ever recorded in the
  # repository. The file is written to every existing nvim config location —
  # a live ~/.config/nvim outside the repository does not read the repository
  # copy until nvim is deploy-wired.
  local default_dir="${HOME}/Documents/notes"
  local default_workspace="Notes"
  local answer_dir="" answer_ws="" display_dir="" workspace="" esc_dir="" esc_ws=""
  local lua_dir pending=0
  local targets=()

  if [ -d "$DOTFILES_DIR/nvim/lua" ]; then
    targets+=("$DOTFILES_DIR/nvim/lua")
  fi
  if [ -d "${HOME}/.config/nvim/lua" ] &&
    { [ "${#targets[@]}" -eq 0 ] || ! [ "${HOME}/.config/nvim/lua" -ef "${targets[0]}" ]; }; then
    targets+=("${HOME}/.config/nvim/lua")
  fi
  if [ "${#targets[@]}" -eq 0 ]; then
    echo "• nvim notes: skipped (no nvim config found)."
    return 0
  fi

  for lua_dir in "${targets[@]}"; do
    [ -f "$lua_dir/user-notes.lua" ] || pending=1
  done
  if [ "$pending" -eq 0 ]; then
    echo "• nvim notes: user-notes.lua already present."
    return 0
  fi

  case "${NVIM_NOTES_SETUP:-prompt}" in
  no)
    echo "• nvim notes: skipped (NVIM_NOTES_SETUP=no)."
    return 0
    ;;
  prompt)
    printf "• nvim notes directory [Enter = %s]: " "$default_dir"
    if ! read -r answer_dir; then
      echo
      echo "  skipped (non-interactive shell)."
      return 0
    fi
    display_dir="${answer_dir:-$default_dir}"
    printf "• nvim workspace name  [Enter = %s]: " "$default_workspace"
    read -r answer_ws || answer_ws=""
    workspace="${answer_ws:-$default_workspace}"
    ;;
  *)
    display_dir="$NVIM_NOTES_SETUP"
    workspace="${NVIM_NOTES_WORKSPACE:-$default_workspace}"
    ;;
  esac

  # Expand a leading ~ and escape the values for Lua double-quoted strings.
  display_dir="${display_dir/#\~/$HOME}"
  esc_dir="${display_dir//\\/\\\\}"
  esc_dir="${esc_dir//\"/\\\"}"
  esc_ws="${workspace//\\/\\\\}"
  esc_ws="${esc_ws//\"/\\\"}"
  # Control characters would break out of the Lua string literal.
  esc_dir="${esc_dir//$'\n'/\\n}"
  esc_dir="${esc_dir//$'\r'/\\r}"
  esc_ws="${esc_ws//$'\n'/\\n}"
  esc_ws="${esc_ws//$'\r'/\\r}"

  for lua_dir in "${targets[@]}"; do
    if [ -f "$lua_dir/user-notes.lua" ]; then
      echo "• nvim notes: $lua_dir/user-notes.lua already present (kept)."
      continue
    fi
    printf 'return {\n  -- Machine-local notes vault (written by install-symlinks.sh, gitignored).\n  notes_dir = "%s",\n  workspace = "%s",\n}\n' \
      "$esc_dir" "$esc_ws" >"$lua_dir/user-notes.lua"
    echo "• nvim notes: $lua_dir/user-notes.lua -> $display_dir (workspace: $workspace)"
  done
}

# --- Requirements (pre-deploy) ---
# Validate the binaries the selected configuration needs, offer ONE batched
# pacman install for everything missing (packages pacman does not know go to
# a manual bucket that is only listed), re-check afterwards and derive the
# deploy gates. Three tiers:
#   compositor — WM_SETUP selection + binary presence ⇒ DEPLOY_SWAY/HYPR
#                (both zero ⇒ the call site aborts before deploying)
#   core       — missing ⇒ the matching config dir and units are skipped
#   scripts    — reported only, never gate a deploy
ensure_requirements() {
  DEPLOY_SWAY=0
  DEPLOY_HYPR=0
  if [ "$WM_SETUP" = "sway" ] || [ "$WM_SETUP" = "both" ]; then
    DEPLOY_SWAY=1
  fi
  if [ "$WM_SETUP" = "hyprland" ] || [ "$WM_SETUP" = "both" ]; then
    DEPLOY_HYPR=1
  fi

  # Gate switches initialization
  GATE_WAYBAR=1
  GATE_SWAYNC=1
  GATE_ROFI=1
  GATE_KITTY=1
  GATE_LSD=1
  GATE_WALLUST=1
  GATE_AWWW=1
  GATE_ZSH=1
  GATE_NMAPPLET=1
  GATE_WLCLIP=1
  GATE_CLIPHIST=1
  GATE_SWAYIDLE=1
  GATE_HYPRIDLE=1

  # scope|tier|check_mode|check_target|pacman package|gate key
  local reqs=(
    # Compositors
    "hypr|compositor|bin|hyprland|hyprland|hypr"
    "sway|compositor|bin|sway|sway|sway"

    # Core system components (Gate dependencies)
    "any|core|bin|waybar|waybar|WAYBAR"
    "any|core|bin|swaync|swaync|SWAYNC"
    "any|core|bin|rofi|rofi-wayland|ROFI"
    "any|core|bin|kitty|kitty|KITTY"
    "any|core|bin|lsd|lsd|LSD"
    "any|core|bin|wallust|wallust|WALLUST"
    "any|core|bin|awww-daemon|awww|AWWW"
    "any|core|bin|zsh|zsh|ZSH"
    "any|core|bin|nm-applet|network-manager-applet|NMAPPLET"
    "any|core|bin|wl-paste|wl-clipboard|WLCLIP"
    "any|core|bin|cliphist|cliphist|CLIPHIST"
    "hypr|core|bin|hypridle|hypridle|HYPRIDLE"
    "sway|core|bin|swayidle|swayidle|SWAYIDLE"

    # Fonts & Base Metapackages (base-devel is a pacman GROUP — never
    # resolvable by -Qq; check a representative member and install the group)
    "any|scripts|bin|make|base-devel|"
    # Lua interpreter: KeyBinds.sh / KeyBindsFzf.sh parse the keybind dump
    "any|scripts|bin|lua|lua|"
    "any|core|pkg|ttf-fira-code|ttf-fira-code|"
    "any|core|pkg|ttf-jetbrains-mono-nerd|ttf-jetbrains-mono-nerd|"
    "any|core|pkg|gsfonts|gsfonts|"

    # CLI / TUI Tools
    "any|scripts|bin|git|git|"
    "any|scripts|bin|gh|github-cli|"
    "any|scripts|bin|bat|bat|"
    "any|scripts|bin|fzf|fzf|"
    "any|scripts|bin|zoxide|zoxide|"
    "any|scripts|bin|calcurse|calcurse|"
    "any|scripts|bin|cava|cava|"
    "any|scripts|bin|pyenv|pyenv|"
    "any|scripts|bin|fastfetch|fastfetch|"
    "any|scripts|bin|nvim|neovim|"
    "any|scripts|bin|rg|ripgrep|"
    "any|scripts|bin|fd|fd|"
    "any|scripts|bin|cargo|cargo|"
    "any|scripts|bin|unzip|unzip|"
    "any|scripts|bin|npm|npm|"
    "any|scripts|bin|pnpm|pnpm|"
    "any|scripts|bin|htop|htop|"
    "any|scripts|bin|amdgpu_top|amdgpu_top|"
    "any|scripts|bin|7zz|7zip|"
    "any|scripts|bin|progress|progress|"
    "any|scripts|bin|patch|patch|"
    "any|scripts|bin|setfacl|acl|"
    "any|scripts|bin|rsync|rsync|"
    "any|scripts|bin|paru|paru|"
    "any|scripts|bin|tuigreet|greetd-tuigreet|"
    "any|scripts|bin|inxi|inxi|"
    "any|scripts|bin|lazygit|lazygit|"
    "any|scripts|bin|wget|wget|"
    "any|scripts|bin|chafa|chafa|"
    "any|scripts|bin|viu|viu|"
    "any|scripts|bin|jq|jq|"
    "any|scripts|bin|yazi|yazi|"
    "any|scripts|bin|lsof|lsof|"

    # Compilers, Runtimes & Dev Tools
    "any|scripts|bin|clang|clang|"
    "any|scripts|pkg|llvm|llvm|"
    "any|scripts|bin|bum|bum|"
    "any|scripts|pkg|nvm|nvm|"
    "any|scripts|bin|biome|biome|"
    "any|scripts|bin|dysk|dysk|"
    "any|scripts|pkg|opencode|opencode|"
    "any|scripts|pkg|python-pip|python-pip|"
    "any|scripts|pkg|tk|tk|"

    # Containers & Virtualization
    "any|scripts|bin|podman|podman|"
    "any|scripts|bin|crun|crun|"
    "any|scripts|bin|fuse-overlayfs|fuse-overlayfs|"

    # GUI / Media / Desktop Integration
    "any|scripts|bin|neovide|neovide|"
    "any|scripts|bin|gnome-keyring-daemon|gnome-keyring|"
    "any|scripts|bin|ueberzugpp|ueberzugpp|"
    "any|scripts|bin|qpwgraph|qpwgraph|"
    "any|scripts|bin|smbd|samba|"
    "any|scripts|bin|magick|imagemagick|"
    "any|scripts|bin|resvg|resvg|"
    "any|scripts|bin|gs|ghostscript|"
    "any|scripts|bin|grim|grim|"
    "any|scripts|bin|slurp|slurp|"
    "any|scripts|bin|yt-dlp|yt-dlp|"
    "any|scripts|bin|qalc|libqalculate|"
    "any|scripts|bin|cmatrix|cmatrix|"
    "any|scripts|bin|gimp|gimp|"
    "any|scripts|bin|firejail|firejail|"
    "any|scripts|bin|libreoffice|libreoffice|"
    "any|scripts|bin|flatpak|flatpak|"
    "any|scripts|bin|xfreerdp|freerdp|"
    "any|scripts|bin|nmcli|networkmanager|"
    # Xwayland ships its binary at /usr/lib/Xorg (not on PATH) — pkg check
    "any|scripts|pkg|xorg-xwayland|xorg-xwayland|"
    "any|scripts|bin|foot|foot|"
    "any|scripts|bin|wpctl|wireplumber|"
    "any|scripts|bin|pavucontrol|pavucontrol|"
    "any|scripts|bin|mpv|mpv|"
    "any|scripts|bin|librewolf|librewolf|"

    # Libraries & Plugins (Pkg Checks)
    "any|scripts|pkg|poppler|poppler|"
    "any|scripts|pkg|libwmf|libwmf|"
    "any|scripts|pkg|libultrahdr|libultrahdr|"
    "any|scripts|pkg|lsp-plugins|lsp-plugins|"
    "any|scripts|pkg|mpv-mpris|mpv-mpris|"
    "any|scripts|pkg|rtkit|rtkit|"
    "any|scripts|pkg|liblrdf|liblrdf|"
    "any|scripts|pkg|rofi-calc|rofi-calc|"
    "any|scripts|pkg|xdg-desktop-portal-gtk|xdg-desktop-portal-gtk|"
    "any|scripts|pkg|foot-terminfo|foot-terminfo|"
    "any|scripts|pkg|pipewire-pulse|pipewire-pulse|"

    # Specific Portals & Lockers
    "hypr|scripts|bin|hyprlock|hyprlock|"
    "sway|scripts|bin|swaylock|swaylock|"
    "hypr|scripts|pkg|xdg-desktop-portal-hyprland|xdg-desktop-portal-hyprland|"
    "sway|scripts|pkg|xdg-desktop-portal-wlr|xdg-desktop-portal-wlr|"

    # Boot
    "any|scripts|bin|grub-install|grub|"
  )

  local scope tier check_mode check_target pkg gate req req_ans desc check_ok
  local -a miss_desc=() miss_install=() miss_manual=()

  # Pass 1 — Collect missing requirements
  for req in "${reqs[@]}"; do
    IFS='|' read -r scope tier check_mode check_target pkg gate <<<"$req"

    if [ "$scope" = "sway" ] && [ "$DEPLOY_SWAY" != 1 ]; then
      continue
    fi
    if [ "$scope" = "hypr" ] && [ "$DEPLOY_HYPR" != 1 ]; then
      continue
    fi

    # Evaluate check_mode
    check_ok=0
    if [ "$check_mode" = "bin" ]; then
      command -v "$check_target" >/dev/null 2>&1 && check_ok=1
    elif [ "$check_mode" = "pkg" ]; then
      pacman -Qq "$check_target" >/dev/null 2>&1 && check_ok=1
    fi

    if [ "$check_ok" -eq 1 ]; then
      continue
    fi

    miss_desc+=("$tier|$check_target|$gate")

    if command -v pacman >/dev/null 2>&1 && pacman -Si "$pkg" >/dev/null 2>&1; then
      miss_install+=("$pkg")
    else
      miss_manual+=("$pkg")
    fi
  done

  # Handle CARLA specific check
  if [ "$CARLA_51_SETUP" = "yes" ] && ! command -v carla >/dev/null 2>&1; then
    miss_desc+=("core|carla|carla")
    if command -v pacman >/dev/null 2>&1 && pacman -Si carla >/dev/null 2>&1; then
      miss_install+=("carla")
    else
      miss_manual+=("carla")
    fi
  fi

  if [ ${#miss_desc[@]} -eq 0 ]; then
    echo "• all requirements satisfied"
    return 0
  fi

  # Interactive prompt for pacman packages
  if [ ${#miss_install[@]} -gt 0 ]; then
    echo "Missing requirements — pacman packages:"
    echo "  ${miss_install[*]}"
    printf "Install them now with pacman? [Y/n]: "
    read -r req_ans || true
    case "${req_ans:-}" in
    "" | y | Y | yes | YES)
      if ! command -v sudo >/dev/null 2>&1; then
        echo "  sudo not found — run later: pacman -S --needed ${miss_install[*]}"
      elif [ ! -t 0 ]; then
        echo "  stdin is not a terminal — run later: sudo pacman -S --needed ${miss_install[*]}"
      else
        trap 'echo; echo "  interrupted — continuing with the requirements checks"' INT
        if sudo pacman -S --needed "${miss_install[@]}"; then
          echo "  installed"
        else
          echo "  warn: pacman did not complete — continuing with the checks"
        fi
        trap - INT
      fi
      ;;
    *)
      echo "  skipped — install them later and re-run to include their configs"
      ;;
    esac
  fi

  if [ ${#miss_manual[@]} -gt 0 ]; then
    echo "Not in the official repos — install manually (AUR/other):"
    echo "  ${miss_manual[*]}"
  fi

  # Pass 2 — Final gate resolution
  if [ ${#miss_desc[@]} -gt 0 ]; then
    for desc in "${miss_desc[@]}"; do
      IFS='|' read -r tier check_target gate <<<"$desc"

      # Re-evaluate in case it was installed during Pass 1
      check_ok=0
      if command -v "$check_target" >/dev/null 2>&1 || pacman -Qq "$check_target" >/dev/null 2>&1; then
        check_ok=1
      fi

      if [ "$check_ok" -eq 1 ]; then
        continue
      fi

      case "$tier" in
      compositor)
        if [ "$gate" = "sway" ]; then
          DEPLOY_SWAY=0
        else
          DEPLOY_HYPR=0
        fi
        echo "• '$check_target' unavailable — the matching configuration will NOT be deployed"
        echo "  (install $check_target and re-run to include it)"
        ;;
      core)
        case "$gate" in
        WAYBAR) GATE_WAYBAR=0 ;;
        SWAYNC) GATE_SWAYNC=0 ;;
        ROFI) GATE_ROFI=0 ;;
        KITTY) GATE_KITTY=0 ;;
        LSD) GATE_LSD=0 ;;
        WALLUST) GATE_WALLUST=0 ;;
        AWWW) GATE_AWWW=0 ;;
        ZSH) GATE_ZSH=0 ;;
        NMAPPLET) GATE_NMAPPLET=0 ;;
        WLCLIP) GATE_WLCLIP=0 ;;
        CLIPHIST) GATE_CLIPHIST=0 ;;
        SWAYIDLE) GATE_SWAYIDLE=0 ;;
        HYPRIDLE) GATE_HYPRIDLE=0 ;;
        carla)
          CARLA_51_SETUP=no
          echo "• carla unavailable — CARLA_51_SETUP set to no"
          ;;
        esac
        if [ "$gate" != "carla" ]; then
          echo "• '$check_target' unavailable — skipping its configuration and units"
        fi
        ;;
      scripts) : ;;
      esac
    done
  fi
  return 0
}
echo "Checking requirements…"
echo
ensure_requirements
if [ "$DEPLOY_HYPR" != 1 ] && [ "$DEPLOY_SWAY" != 1 ]; then
  echo "ABORT: none of the selected compositors is available — nothing was deployed." >&2
  echo "  (packages offered above may already be installed; configs untouched.)" >&2
  echo "  Install one of the selected compositors and re-run." >&2
  exit 1
fi
echo

# --- Deploy ---
echo "Deploying (mode: $MODE)…"
echo

# Script roots deploy AFTER the compositor trees — see the per-compositor
# block below: ~/.config/sway must exist as a real, merge-deployed directory
# before the sway roots land in it (see deploy_dir_entries).

# Configuration directories
# Hyprland-only: skipped whenever the hyprland side is not deployed (no
# animation directory to deploy — README matrix).
if [ "$DEPLOY_HYPR" = 1 ]; then
  deploy_dir "$DOTFILES_DIR/hypr/animations" "$HOME/.config/hypr/animations"
fi
deploy_dir "$DOTFILES_DIR/calcurse" "$HOME/.config/calcurse"
deploy_dir "$DOTFILES_DIR/cava" "$HOME/.config/cava"
deploy_file "$DOTFILES_DIR/checkit/checkit.conf" "$HOME/.config/checkit/checkit.conf"
deploy_dir "$DOTFILES_DIR/htop" "$HOME/.config/htop"
if [ "$GATE_KITTY" = 1 ]; then
  deploy_dir "$DOTFILES_DIR/kitty" "$HOME/.config/kitty"
else
  echo "• skip ~/.config/kitty (kitty unavailable)"
fi
if [ "$GATE_LSD" = 1 ]; then
  deploy_dir "$DOTFILES_DIR/lsd" "$HOME/.config/lsd"
else
  echo "• skip ~/.config/lsd (lsd unavailable)"
fi
deploy_dir "$DOTFILES_DIR/mpv" "$HOME/.config/mpv"
if [ "$GATE_ROFI" = 1 ]; then
  deploy_dir "$DOTFILES_DIR/rofi" "$HOME/.config/rofi"
else
  echo "• skip ~/.config/rofi (rofi unavailable)"
fi
deploy_dir "$DOTFILES_DIR/sc-im" "$HOME/.config/sc-im"
if [ "$GATE_SWAYNC" = 1 ]; then
  deploy_dir "$DOTFILES_DIR/swaync" "$HOME/.config/swaync"
else
  echo "• skip ~/.config/swaync (swaync unavailable)"
fi
# wallust under sway ships as a REAL copy with the Hyprland hooks stripped:
# wallust recreates every template target on each wallpaper change, and the
# hyprland/hyprlock hooks would rebuild ~/.config/hypr on a host that must
# not have one. Dev mode loses live editing of this one file under sway;
# templates and every other wallust file deploy normally. A missing wallust
# binary skips the whole directory — nothing loads colours it cannot
# regenerate.
if [ "$GATE_WALLUST" != 1 ]; then
  echo "• skip ~/.config/wallust (wallust unavailable)"
elif [ "$DEPLOY_HYPR" != 1 ]; then
  if [ -L "$HOME/.config/wallust" ]; then
    rm -f "$HOME/.config/wallust"
  fi
  mkdir -p "$HOME/.config/wallust"
  cp -a "$DOTFILES_DIR/wallust/." "$HOME/.config/wallust/"
  sed -i \
    -e '/^hyprland = { template = "colors-hyprland.lua.template"/d' \
    -e '/^hyprlock = { template = "colors-hyprlock.conf.template"/d' \
    -e '/^hyprland = "hyprctl reload || true"/d' \
    "$HOME/.config/wallust/wallust.toml"
  echo "• $HOME/.config/wallust  (copy, hyprland hooks stripped)"
else
  deploy_dir "$DOTFILES_DIR/wallust" "$HOME/.config/wallust"
fi
if [ "$GATE_WAYBAR" = 1 ]; then
  deploy_dir "$DOTFILES_DIR/waybar" "$HOME/.config/waybar"
else
  echo "• skip ~/.config/waybar (waybar unavailable)"
fi

# Desktop toolkit theming (GTK + Qt), grouped under theming/. Kvantum is
# deployed per file: the 58 installed theme directories that sit next to
# kvantum.kvconfig must stay visible, so ~/.config/Kvantum cannot be replaced
# by a whole-directory symlink.
deploy_dir "$DOTFILES_DIR/theming/gtk-3.0" "$HOME/.config/gtk-3.0"
deploy_dir "$DOTFILES_DIR/theming/gtk-4.0" "$HOME/.config/gtk-4.0"
deploy_dir "$DOTFILES_DIR/theming/qt5ct" "$HOME/.config/qt5ct"
deploy_dir "$DOTFILES_DIR/theming/qt6ct" "$HOME/.config/qt6ct"
deploy_files "$DOTFILES_DIR/theming/Kvantum" "$HOME/.config/Kvantum"
deploy_file "$DOTFILES_DIR/theming/gtkrc-2.0" "$HOME/.gtkrc-2.0"

# Custom XKB layouts. libxkbcommon searches $XDG_CONFIG_HOME/xkb
# (~/.config/xkb) before the system tree, so no root access is required for
# kb_layout entries such as "usx".
deploy_dir "$DOTFILES_DIR/xkb" "$HOME/.config/xkb"

# WirePlumber drop-ins. libwireplumber merges
# ~/.config/wireplumber/wireplumber.conf.d/*.conf in alphanumeric order over
# the stock files in /usr/share/wireplumber/wireplumber.conf.d/.
deploy_dir "$DOTFILES_DIR/wireplumber" "$HOME/.config/wireplumber"

# Notification sound theme: the custom ids that scripts/lib/swaync-sound plays.
# Deployed under ~/.local/share/sounds so canberra resolves it without root.
if [ "$GATE_SWAYNC" = 1 ]; then
  deploy_dir "$DOTFILES_DIR/sounds/electrodesktop" "$HOME/.local/share/sounds/electrodesktop"
else
  echo "• skip ~/.local/share/sounds/electrodesktop (swaync unavailable)"
fi

# Carla 5.1 surround project and LSP plugin states. carla-virtual-5.1-sink.sh
# reads $HOME/.SettingsAudio/SoundSetting2CHto6CH.carxp and exits 1 without it,
# which aborts carla-backend.service. Gated with the stack itself.
if [ "$CARLA_51_SETUP" = "yes" ]; then
  deploy_dir "$DOTFILES_DIR/.SettingsAudio" "$HOME/.SettingsAudio"
fi

# Hyprland top-level configuration files (skipped when the hyprland side is
# not deployed: hyprlock/hypridle/hyprland.lua are Hyprland-only)
if [ "$DEPLOY_HYPR" = 1 ]; then
  deploy_file "$DOTFILES_DIR/hypr/hyprlock.conf" "$HOME/.config/hypr/hyprlock.conf"
  deploy_file "$DOTFILES_DIR/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
  deploy_file "$DOTFILES_DIR/hypr/hypridle.conf" "$HOME/.config/hypr/hypridle.conf"
fi

# Sway configuration (migratable subset): the tree (config, conf.d/*,
# swayidle.conf), the lock screen at swaylock's default search path, and the
# session launcher exporting the portable environment subset. Skipped when
# the sway side is not deployed. Merged per entry (deploy_dir_entries):
# ~/.config/sway also hosts the script roots, so the directory itself is
# never swapped.
if [ "$DEPLOY_SWAY" = 1 ]; then
  deploy_dir_entries "$DOTFILES_DIR/sway" "$HOME/.config/sway"
  deploy_file "$DOTFILES_DIR/sway/swaylock.conf" "$HOME/.config/swaylock/config"
  deploy_file "$DOTFILES_DIR/sway/session" "$HOME/.local/bin/sway-session"
fi

# Script roots — one pair per compositor so WM_SETUP=sway never creates
# ~/.config/hypr, deployed AFTER the trees (the sway pair lands inside the
# merge-deployed ~/.config/sway). Under WM_SETUP=both both pairs deploy: sway
# configs bind their own root, hyprland configs theirs, and the session
# startup publishes DOTFILES_SCRIPTS/DOTFILES_USERSCRIPTS for the shared
# waybar/swaync configs.
if [ "$DEPLOY_SWAY" = 1 ]; then
  deploy_dir "$SCRIPTS_DIR/core_hypr" "$HOME/.config/sway/scripts"
  deploy_dir "$SCRIPTS_DIR/user" "$HOME/.config/sway/UserScripts"
fi
if [ "$DEPLOY_HYPR" = 1 ]; then
  deploy_dir "$SCRIPTS_DIR/core_hypr" "$HOME/.config/hypr/scripts"
  deploy_dir "$SCRIPTS_DIR/user" "$HOME/.config/hypr/UserScripts"
else
  # Re-run hygiene: retire the hypr roots a previous hyprland-mode deploy
  # left behind plus the regenerable wallust/wallpaper-effect outputs, then
  # drop ~/.config/hypr if nothing else is in it. Hand-placed leftovers
  # (hyprland.lua, hyprlock.conf, hypridle.conf, animations) are never
  # removed — they only exist after a deliberate hyprland-mode run.
  for stale in scripts UserScripts colors.lua wallust wallpaper_effects; do
    stale_path="$HOME/.config/hypr/$stale"
    if [ -L "$stale_path" ]; then
      rm -f -- "$stale_path"
      echo "• retired ~/.config/hypr/$stale (hyprland side not deployed)"
    elif [ -e "$stale_path" ]; then
      # Real user data is never deleted here: keep it under a backup name.
      backup "$stale_path"
      echo "• kept ~/.config/hypr/$stale as a backup (real path, not deleted)"
    fi
  done
  rmdir "$HOME/.config/hypr" 2>/dev/null || true
fi

# Interactive Zsh configuration — zsh/.zshrc is the source of truth and any
# edit made through ~/.zshrc lands in the repository (dev mode). The whole
# set is gated: without the zsh binary there is no shell to consume it.
if [ "$GATE_ZSH" = 1 ]; then
  deploy_file "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"

  # Modular configuration sourced by ~/.zshrc. The XDG directory is filled file
  # by file so ~/.config/zsh keeps its own runtime state (.zsh_history,
  # .zcompcache) instead of turning into a symlink to the repository.
  deploy_file "$DOTFILES_DIR/zsh/alias.zsh" "$HOME/.config/zsh/alias.zsh"
  deploy_file "$DOTFILES_DIR/zsh/manpages.zsh" "$HOME/.config/zsh/manpages.zsh"
  deploy_file "$DOTFILES_DIR/zsh/p10k.zsh" "$HOME/.p10k.zsh"
  deploy_file "$DOTFILES_DIR/zsh/fzf.zsh" "$HOME/.fzf.zsh"

  # Prompt engine and the zsh plugins sourced by ~/.zshrc. Vendored in the
  # repository (no root, no network): /usr/share/zsh/plugins on the host was an
  # unowned manual copy.
  deploy_dir "$DOTFILES_DIR/zsh/powerlevel10k" "$HOME/.config/powerlevel10k"
  deploy_dir "$DOTFILES_DIR/zsh/plugins" "$HOME/.local/share/zsh/plugins"
else
  echo "• skip zsh configuration (zsh unavailable)"
fi

# core_hypr executable exposed on PATH (deployed without the .sh suffix) — the
# source of truth stays in core_hypr/ and is invoked by hypridle as
# ~/.local/bin/screensaver-cmatrix.
deploy_file "$SCRIPTS_DIR/core_hypr/screensaver-cmatrix.sh" "$HOME/.local/bin/screensaver-cmatrix"

# System + bin executables on PATH
deploy_files "$SCRIPTS_DIR/system" "$HOME/.local/bin"
deploy_files "$SCRIPTS_DIR/bin" "$HOME/.local/bin"

# Helper scripts invoked by other programs (Waybar, systemd, SwayNC) — kept off
# PATH so they are never picked up by command lookup or shell completion.
# The two Carla launchers only matter when the stack is deployed
# (carla-backend.service, pipewire-virtual-sink.service).
if [ "$CARLA_51_SETUP" = "no" ]; then
  for stale in carla-virtual-5.1-sink virtual-5.1-sink; do
    if [ -e "$HOME/.local/lib/$stale" ] || [ -L "$HOME/.local/lib/$stale" ]; then
      rm -f "$HOME/.local/lib/$stale"
      echo "• retired ~/.local/lib/$stale (CARLA_51_SETUP=no)"
    fi
  done
  deploy_files "$SCRIPTS_DIR/lib" "$HOME/.local/lib" \
    carla-virtual-5.1-sink.sh virtual-5.1-sink.sh
else
  deploy_files "$SCRIPTS_DIR/lib" "$HOME/.local/lib"
fi

# User systemd units: copied (never linked) and the manager reloaded. The
# one-time enablement wiring lives in README step 3. Skips follow the
# requirements result: a compositor that is not deployed drops its session
# target and idle manager, a missing core binary drops its unit (waybar takes
# nm-applet and the whole drop-in dir with it), CARLA_51_SETUP=no drops the
# Carla pair and the audio drop-in. Declined files from previous runs are
# retired before the reload so the manager sees the final set, and the
# pre-split 10-pipewire-target.conf drop-in is always retired in favour of
# the per-mode trio.
UNIT_SKIPS=()
if [ "$DEPLOY_HYPR" != 1 ]; then
  UNIT_SKIPS+=(hyprland-session.target hypridle.service
    waybar.service.d/11-hyprland-session.conf)
fi
if [ "$DEPLOY_SWAY" != 1 ]; then
  UNIT_SKIPS+=(sway-session.target swayidle.service
    waybar.service.d/12-sway-session.conf)
fi
if [ "$GATE_WAYBAR" != 1 ]; then
  UNIT_SKIPS+=(waybar.service nm-applet.service waybar.service.d)
fi
if [ "$GATE_AWWW" != 1 ]; then
  UNIT_SKIPS+=(awww-daemon.service)
fi
if [ "$GATE_NMAPPLET" != 1 ]; then
  UNIT_SKIPS+=(nm-applet.service)
fi
if [ "$GATE_HYPRIDLE" != 1 ]; then
  UNIT_SKIPS+=(hypridle.service)
fi
if [ "$GATE_SWAYIDLE" != 1 ]; then
  UNIT_SKIPS+=(swayidle.service)
fi
if [ "$GATE_WLCLIP" != 1 ] || [ "$GATE_CLIPHIST" != 1 ]; then
  UNIT_SKIPS+=(wl-paste-cliphist.service)
fi
if [ "$CARLA_51_SETUP" = "no" ]; then
  UNIT_SKIPS+=(pipewire-virtual-sink.service carla-backend.service
    waybar.service.d/10-pipewire.conf)
fi

legacy_dropin="$HOME/.config/systemd/user/waybar.service.d/10-pipewire-target.conf"
if [ -e "$legacy_dropin" ] || [ -L "$legacy_dropin" ]; then
  rm -f "$legacy_dropin"
  echo "• retired 10-pipewire-target.conf (split into per-mode drop-ins)"
fi

if [ ${#UNIT_SKIPS[@]} -gt 0 ]; then
  for unit_file in "${UNIT_SKIPS[@]}"; do
    if [ -e "$HOME/.config/systemd/user/$unit_file" ]; then
      rm -f "$HOME/.config/systemd/user/$unit_file"
      echo "• retired $unit_file (not selected for this mode)"
    fi
  done
  deploy_units "$SCRIPTS_DIR/system/systemd-units" "$HOME/.config/systemd/user" \
    "${UNIT_SKIPS[@]}"
else
  deploy_units "$SCRIPTS_DIR/system/systemd-units" "$HOME/.config/systemd/user"
fi

# [Install] orientation — the deployed copies declare ONLY the selected
# compositor's session target: the repository source keeps the dual
# WantedBy lines (one tracked unit serves every mode) and this rewrite
# customizes each host, so `systemctl --user enable` wires exactly one
# target. nm-applet hangs off waybar.service and the per-compositor idle
# managers already ship a single orientation — both are untouched.
UNITS_ORIENTED=""
if [ "$DEPLOY_SWAY" = 1 ] && [ "$DEPLOY_HYPR" != 1 ]; then
  sed -i '/^WantedBy=hyprland-session\.target$/d' "$HOME/.config/systemd/user/"*.service
  UNITS_ORIENTED=1
  echo "• [Install] oriented to sway-session.target"
elif [ "$DEPLOY_HYPR" = 1 ] && [ "$DEPLOY_SWAY" != 1 ]; then
  sed -i '/^WantedBy=sway-session\.target$/d' "$HOME/.config/systemd/user/"*.service
  UNITS_ORIENTED=1
  echo "• [Install] oriented to hyprland-session.target"
fi
if [ -n "$UNITS_ORIENTED" ]; then
  if command -v systemctl >/dev/null 2>&1 && systemctl --user daemon-reload >/dev/null 2>&1; then
    echo "  daemon-reload ok"
  else
    echo "  warn: systemctl --user daemon-reload unavailable (skipped)"
  fi
fi

echo
echo "Deployment complete (mode: $MODE, compositor: $WM_SETUP, carla51: $CARLA_51_SETUP)."
if [ "$MODE" = "prod" ]; then
  echo "Note: re-run with 'dev' to switch back to live symlinks."
fi

# --- Host prerequisites ---
echo
echo "Checking host prerequisites…"
echo
ensure_input_group
ensure_sound_theme
ensure_color_scheme
ensure_gtk4_theme_links
ensure_cava_theme
ensure_notes_dir
