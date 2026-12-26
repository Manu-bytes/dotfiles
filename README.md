# Dotfiles — Manu-Bytes

![License](https://img.shields.io/badge/license-GPLv3-blue.svg)
![Hyprland](https://img.shields.io/badge/Hyprland-0.57.2-cyan.svg)
![Waybar](https://img.shields.io/badge/Waybar-0.16.0-green.svg)
![Language](https://img.shields.io/badge/language-Bash%20%7C%20Zsh%20%7C%20Lua-lima.svg)
![Platform](https://img.shields.io/badge/platform-linux%20%7C%20wayland-orange.svg)

Personal configuration files for Hyprland 0.57.2 (Lua API) on Arch Linux, with
an optional Sway case (migratable subset, chosen at install time).

Inspired by [JaKooLit's Hyprland dots](https://github.com/JaKooLit/Hyprland-Dots)
and rewritten for the Lua configuration API by Manu-Bytes.

## ✨ Features

- **Hyprland 0.57 with the Lua API:** modular `UserConfig` (monitors, input,
  decoration, animations, keybinds, window and workspace rules, environment,
  startup and permissions) loaded from `hypr/hyprland.lua`.
- **Optional Sway case:** the same repository deploys a migratable subset
  (`WM_SETUP=hyprland|sway|both`) with per-compositor script roots and units.
- **Gated symlink installer:** `scripts/install-symlinks.sh` validates
  requirements, backs up real files before replacing them and deploys
  everything under `$HOME` (`MODE=dev` links, `MODE=prod` copies).
- **Waybar, SwayNC, Rofi and Wallust:** layouts and themes on generated
  colours, plus the `swaync-sound` keyword-to-sound notification hook.
- **Wayland session units:** systemd user units for the session target and
  daemons (waybar, swaync, hypridle, awww, cliphist, nm-applet and the
  optional Carla stack).
- **Pinned Weather submodule:** the Waybar weather widget lives in
  [Manu-bytes/Weather](https://github.com/Manu-bytes/Weather) and is pinned by
  commit.

## 📁 Directory Structure

```
dotfiles/
├── hypr/                    # Hyprland 0.57.2 modular Lua configuration
│   ├── hyprland.lua         # Main entry point
│   └── UserConfig/
│       ├── init.lua         # UserConfig loader
│       ├── monitors.lua     # Monitor definitions
│       ├── variables.lua    # Global variables, app aliases
│       ├── input.lua        # Keyboard, mouse, touchpad
│       ├── general.lua      # Layout, gaps, borders
│       ├── decoration.lua   # Blur, shadow, rounding
│       ├── animations.lua   # Animation curves and speeds
│       ├── keybinds.lua     # Keybinding definitions
│       ├── window-rules.lua # Window rules (floating, opacity, etc.)
│       ├── workspace-rules.lua # Workspace assignments
│       ├── environment.lua  # Environment variables
│       ├── startup.lua      # Autostart applications
│       └── permissions.lua  # XDG portal permissions
├── sway/                    # Sway case: migratable subset (config, conf.d/, idle, lock, session)
├── scripts/
│   ├── core_hypr/           # Hyprland-specific scripts
│   ├── user/                # User utility scripts (Weather is a submodule)
│   ├── system/              # User-invoked scripts + systemd user units
│   ├── lib/                 # Helpers invoked by Waybar/systemd/SwayNC (off PATH)
│   ├── bin/                 # PATH executables (mgit + zsh CLI helpers)
│   └── install-symlinks.sh  # Symlink installer
├── kitty/                   # Kitty terminal (Dracula default, wallust include dormant)
├── cava/                    # CAVA audio visualizer (config, shaders, wallust theme)
├── calcurse/                # Calcurse calendar (conf + keybindings)
├── checkit/                 # Checkit integrity-verifier config (~/.config/checkit)
├── htop/                    # htop process monitor (baseline config)
├── lsd/                     # LSD next-gen ls (Dracula colours + icons)
├── mpv/                     # mpv media player config
├── sc-im/                   # SC-IM spreadsheet (scimrc + Dracula theme)
├── rofi/                    # Rofi launchers and themes
├── wallust/                 # Dynamic colour templates (Hyprland, Rofi, SwayNC, Waybar)
├── swaync/                  # Sway Notification Center (0.12.7) config + assets
├── theming/                 # GTK + Qt toolkit theming (gtk-3.0, gtk-4.0, qt5ct, qt6ct, Kvantum, gtkrc-2.0)
├── waybar/                  # Waybar (0.16.0) configs, styles and modules — entry points: `config` (layout) + `style.css` (theme)
├── wireplumber/             # WirePlumber drop-ins (SPA-JSON settings)
├── sounds/                  # Sound themes (~/.local/share/sounds/electrodesktop)
├── xkb/                     # Custom keyboard layouts (~/.config/xkb)
├── nvim/                    # Neovim configuration (LazyVim)
├── neovide/                 # Neovim GUI config
├── zsh/                      # Zsh package (rc, modules, prompt, plugins)
├── grub/                    # GRUB theme and config (manual install)
├── ufw/                     # UFW helper for libvirt bridges (manual, root-required, not deployed)
└── .SettingsAudio/          # Carla 5.1 project and LSP plugin states
```

## 🧩 Scripts

### core_hypr/ — 31 scripts

| Script | Description | Bind |
|--------|-------------|------|
| `AirplaneMode.sh` | Toggle wireless (wifi/BT) via rfkill | SwayNC quick toggle |
| `Animations.sh` | Apply animation presets via hyprctl eval | `SUPER SHIFT A` |
| `Brightness.sh` | Monitor backlight control (brightnessctl) | Waybar scroll |
| `BrightnessKbd.sh` | Keyboard backlight control (brightnessctl) | Not bound |
| `ChangeBlur.sh` | Toggle blur (off/light/heavy) | `SUPER SHIFT B` |
| `ChangeLayout.sh` | Cycle dwindle/master layout | `SUPER ALT L` |
| `ClipManager.sh` | Clipboard manager (cliphist + rofi) | `SUPER ALT V` |
| `GameMode.sh` | Toggle gamemode (disable effects) | `SUPER SHIFT G` |
| `screensaver-cmatrix.sh` | cmatrix screensaver (kitty) | Hypridle/swayidle (300 s idle) |
| `KeyBinds.sh` | Keybind browser (rofi sub-modes, Lua config) | `SUPER SHIFT K` |
| `KeyBindsFzf.sh` | Keybind browser popup (kitty + fzf, Lua config) | `SUPER H` |
| `keybinds_dump.lua` | Keybind dump helper (Lua) feeding the browsers | Used by `KeyBinds*` |
| `KillActiveProcess.sh` | Kill active window process | Defined in keybinds |
| `LockScreen.sh` | Launch the locker (hyprlock/swaylock, session-aware, idempotent) | `CTRL ALT L` |
| `MediaCtrl.sh` | Media controls via playerctl | `SUPER F5-F8` |
| `Polkit.sh` | Launch polkit agent | Not bound (manual) |
| `PortalHyprland.sh` | Restart xdg-desktop-portal | Not bound (manual) |
| `QuickEdit.sh` | Edit Lua config files via rofi | `SUPER E` |
| `Reconnect-Monitor.sh` | Toggle DPMS + restore effects | Not bound (manual) |
| `Refresh.sh` | Full UI refresh (waybar/rofi/swaync) | `SUPER ALT R` |
| `RefreshNoWaybar.sh` | Refresh without restarting waybar | Used by wallpaper scripts |
| `ScreenShot.sh` | Screenshots (grim/slurp/swappy) | `SUPER Print` |
| `Sounds.sh` | System sound effects (screenshot, volume, error) | Called by `Volume.sh` |
| `TouchPad.sh` | Toggle touchpad on/off | Not bound (manual) |
| `UptimeNixOS.sh` | Uptime parser fallback for `uptime -p` | hyprlock clock |
| `Volume.sh` | Volume and microphone control (wpctl) | `SUPER F9-F11`, Waybar |
| `WallpaperAutoChange.sh` | Auto-rotate wallpapers from directory | Not bound (manual) |
| `WallpaperEffects.sh` | ImageMagick effects via rofi | `SUPER SHIFT W` |
| `WallpaperRandom.sh` | Set random wallpaper | `CTRL ALT W` |
| `WallpaperSelect.sh` | Select wallpaper via rofi | `SUPER Q` |
| `WallustSwww.sh` | Wallust color extraction + symlink | Used by wallpaper scripts |

### user/ — 11 scripts

| Script | Description | Bind |
|--------|-------------|------|
| `DarkLight.sh` | Dark/light theme switcher (dormant) | None — click handler commented out in waybar |
| `RofiBeats.sh` | Music player (local + online) via rofi + mpv | Defined in keybinds |
| `RofiCalc.sh` | Calculator (rofi-calc plugin, live results) | `SUPER ALT C` |
| `RofiEmoji.sh` | Emoji picker via rofi | Defined in keybinds |
| `RofiSearch.sh` | Web search via rofi | Defined in keybinds |
| `WaybarCava.sh` | Cava audio visualizer for waybar | Waybar module |
| `WaybarLayout.sh` | Waybar layout selector | `SUPER ALT B` |
| `WaybarStyles.sh` | Waybar style selector | `SUPER CTRL B` |
| `Weather/` | Weather widget (git submodule): `Weather.py` used by Waybar, `Weather.sh` fallback | Waybar `custom/weather` |
| `PowerMenu.sh` | Power menu (rofi) | `CTRL ALT P` |
| `ZshChangeTheme.sh` | Oh-My-Zsh theme switcher (requires `~/.oh-my-zsh`, absent here) | Not bound |

> **Weather setup** (`scripts/user/Weather/`, git submodule): the widget runs
> `~/.local/share/.virtualenvs/weather/bin/python3`; create that venv, install
> `scripts/user/Weather/requirements.txt` (Playwright is pinned), run
> `playwright install chromium`, and copy
> `scripts/user/Weather/examples/location_weather.conf.example` to
> `~/.config/location_weather.conf`. `Weather.sh` is the no-venv fallback.

### system/ — user-invoked scripts + user units

| Script | Description |
|--------|-------------|
| `launch-virtmanager.sh` | Virtual Machine Manager launcher (libvirt) |

`systemd-units/` ships the session stack — `awww-daemon`, `hypridle`,
`nm-applet`, `swayidle`, `waybar` and `wl-paste-cliphist`, plus the
`carla-backend` / `pipewire-virtual-sink` pair deployed only under
`CARLA_51_SETUP=yes`, the `hyprland-session.target` / `sway-session.target`
they hang from and the per-mode `waybar.service.d/` drop-ins. The installer
copies them into `~/.config/systemd/user/` and reloads the manager; README
step 3 covers the one-time `enable` wiring.

### lib/ — helpers invoked by programs (off `PATH`)

| Script | Description | Invoked by |
|--------|-------------|-----------|
| `amdgpu-metrics.sh` | AMD GPU usage widget | Waybar `amdgpu-metrics` |
| `NetworkInfo.sh` | Network interface widget | Waybar `NetworkInfo` |
| `wl-focused-output` | Focused output name (sway first, Hyprland fallback) | Wallpaper + Wallust scripts |
| `carla-virtual-5.1-sink.sh` | Carla 5.1 surround sink launcher | `carla-backend.service` |
| `notysms` | Incoming SMS notification | `gammu-smsd` `RunOnReceive` hook |
| `swaync-sound` | Notification sound selector (keyword → sound-id) | SwayNC `scripts` hook |
| `virtual-5.1-sink.sh` | Virtual 5.1 surround sink (pw-loopback) | `pipewire-virtual-sink.service` |

> `swaync-sound` resolves its ids against the vendored `electrodesktop` theme.
> Its `Critical`-urgency fallback targets `warning-alert-this-is-not-a-test`,
> which ships as a real Ogg Vorbis file in the theme
> (`sounds/electrodesktop/stereo/warning-alert-this-is-not-a-test.oga`).

#### Incoming SMS (`notysms`)

`notysms` turns a received SMS into a desktop notification. It is wired as
`gammu-smsd`'s receive hook: the daemon exports the message in the hook's
environment and the script forwards it through `fyi`.

```ini
[smsd]
RunOnReceive = /home/<user>/.local/lib/notysms
```

- The payload comes from gammu, never from arguments. `SMS_1_NUMBER` is the
  sender. The body is read from `DECODED_1_TEXT`…`DECODED_n_TEXT` whenever
  `DECODED_PARTS` is greater than zero (multipart SMS) and from `SMS_1_TEXT`
  otherwise, because `SMS_1_TEXT` alone holds only the first physical part.
  8-bit/binary messages carry no text and are reported as such.
- `~/.gammurc` and `~/.smsdrc` stay **outside** this repository: `.smsdrc`
  holds the SIM `PIN`. The only change needed there is `RunOnReceive`
  (optionally `RunOnFailure` to surface modem/init failures).
- `gammu-smsd` must run inside the user session so the hook inherits
  `DBUS_SESSION_BUS_ADDRESS`. A system-wide daemon cannot reach SwayNC and the
  notification is lost; `LogFile = syslog` keeps the hook's exit status visible.
- SMSD waits for the hook to terminate, so a blocked `fyi` delays the next
  receive.
- The SwayNC sound hook routes these notifications to the shared notification
  sound: the `sms` keyword in `swaync-sound`'s vocabulary matches the
  `SMS de <number>` summary, so an SMS never falls through to the unmatched
  `dialog-warning` fallback. Severity keywords in the message body still win,
  because that rule keeps its position in the evaluation order.

### bin/ — Executables

| Script | Description |
|--------|-------------|
| `mgit` | Git wrapper for manu-bytes user |
| `sanitize_name` | Recursively sanitize file/directory names (strip tags, unsafe chars) |
| `settarget` | Write `<ip> <name>` to `~/.config/security-reports/target` for pentest helpers |
| `mkt` | Create the standard `nmap`/`content`/`exploits` working directories |
| `extractPorts` | Extract IP + open ports from nmap output, copy ports to clipboard |
| `rmk` | Hard-erase a file (DoD scrub + shred) |

## 🛠 Installation

### 1. Clone repository

```bash
git clone --recurse-submodules https://github.com/Manu-bytes/dotfiles.git ~/.config/dotfiles
```

`scripts/user/Weather/` is a git submodule pinned to a commit of
[Manu-bytes/Weather](https://github.com/Manu-bytes/Weather). A clone fetched
without `--recurse-submodules` leaves that directory empty (the Waybar weather
widget then fails silently); finish it with:

```bash
git -C ~/.config/dotfiles submodule update --init --recursive
```

### 2. Install symlinks

```bash
cd ~/.config/dotfiles
bash scripts/install-symlinks.sh
```

This creates:
- `~/.config/sway/scripts` → `scripts/core_hypr/` + `~/.config/sway/UserScripts` → `scripts/user/` (**`WM_SETUP=sway|both`**)
- `~/.config/hypr/scripts` → `scripts/core_hypr/` + `~/.config/hypr/UserScripts` → `scripts/user/` (**`WM_SETUP=hyprland|both`** — `WM_SETUP=sway` never creates `~/.config/hypr`; a re-run retires stale roots from a previous hyprland-mode deploy)
- `~/.config/hypr/animations` → `hypr/animations/` (**`WM_SETUP=hyprland|both`** — skipped under `WM_SETUP=sway`)
- `~/.config/sway` → `sway/` (merged per entry — main config + `conf.d/` modules + `swayidle.conf` + `swaylock.conf` + `session`: every top-level entry of `sway/`; the `wallust/` folder inside is generated and gitignored — **`WM_SETUP=sway|both`**)
- `~/.config/swaylock/config` → `sway/swaylock.conf` (lock screen at swaylock's default search path — **`WM_SETUP=sway|both`**)
- `~/.local/bin/sway-session` → `sway/session` (session launcher exporting the portable environment subset — **`WM_SETUP=sway|both`**)
- `~/.config/cava` → `cava/` (audio visualizer; `themes/wallust` is regenerated by wallust on every wallpaper change and seeded from `themes/fallback-dark` on first deploy — cava exits without it)
- `~/.config/calcurse` → `calcurse/` (calendar configuration + keybindings)
- `~/.config/checkit/checkit.conf` → `checkit/checkit.conf` (single file: Checkit integrity-verifier mode)
- `~/.config/htop` → `htop/` (process monitor baseline; `htop_history` is host state, gitignored)
- `~/.config/kitty` → `kitty/` (terminal emulator; **gated**: requires `kitty`)
- `~/.config/lsd` → `lsd/` (next-gen `ls`: Dracula colour theme, icons, config)
- `~/.config/mpv` → `mpv/` (media player: 48 kHz audio output)
- `~/.config/sc-im` → `sc-im/` (spreadsheet: sc-imrc + Dracula theme)
- `~/.config/rofi` → `rofi/`
- `~/.config/swaync` → `swaync/`
- `~/.config/wallust` → `wallust/` (**`WM_SETUP=sway`**: real copy with the `hyprland`/`hyprlock` hooks stripped, so wallpaper changes never recreate `~/.config/hypr` — dev mode loses live editing of `wallust.toml` only)
- `~/.config/waybar` → `waybar/` (**linked** under `MODE=dev`, **copied** under `MODE=prod`; step 5 covers the layout and theme entry points)
- `~/.config/gtk-3.0`, `~/.config/gtk-4.0`, `~/.config/qt5ct`, `~/.config/qt6ct` → `theming/` (GTK3/GTK4 and Qt5/Qt6 toolkit settings + Catppuccin palettes)
- `~/.config/Kvantum/kvantum.kvconfig` → `theming/Kvantum/kvantum.kvconfig` (**per file**: the installed theme directories next to it must stay visible)
- `~/.gtkrc-2.0` → `theming/gtkrc-2.0` (GTK2 config; read from `$HOME`, not `.config`)
- `~/.config/xkb` → `xkb/` (custom keyboard layouts, no root required)
- `~/.config/wireplumber` → `wireplumber/` (WirePlumber drop-ins, e.g. `linking.follow-default-target`)
- `~/.local/share/sounds/electrodesktop` → `sounds/electrodesktop/` (sound theme played by the SwayNC sound hook)
- `~/.SettingsAudio` → `.SettingsAudio/` (Carla 5.1 project and LSP states, read by `carla-backend.service` — **`CARLA_51_SETUP=yes`** only)
- `~/.config/systemd/user/` → `scripts/system/systemd-units/` (services, both session targets and the per-mode `waybar.service.d/` drop-ins — **copied**, never linked, then `daemon-reload`; `WM_SETUP=sway` omits `hyprland-session.target`/`hypridle.service` and the Hyprland orientation drop-in, `CARLA_51_SETUP=no` omits the Carla pair and `waybar.service.d/10-pipewire.conf`)
- `~/.local/bin/<name>` → `scripts/bin/*` and `scripts/system/*` (`.sh` stripped, invoked from the CLI)
- `~/.local/lib/<name>` → `scripts/lib/*` (`.sh` stripped, helpers invoked by Waybar, systemd and SwayNC — kept off `PATH`)
- `~/.zshrc` → `zsh/.zshrc` (interactive Zsh configuration)
- `~/.config/zsh/alias.zsh` and `~/.config/zsh/manpages.zsh` → `zsh/` (modules sourced by `.zshrc` — filled file by file so the directory keeps its own runtime state: `.zsh_history`, `.zcompcache`)
- `~/.p10k.zsh` → `zsh/p10k.zsh` (Powerlevel10k prompt configuration)
- `~/.fzf.zsh` → `zsh/fzf.zsh` (fzf shell integration, pacman package)
- `~/.config/powerlevel10k` → `zsh/powerlevel10k/` (vendored prompt engine)
- `~/.local/share/zsh/plugins` → `zsh/plugins/` (vendored `zsh-completions`, `zsh-autosuggestions`, `fast-syntax-highlighting` and `zsh-sudo`, sourced by `.zshrc` — no root, no network)

> The manual copies that used to live in `/usr/share/zsh/plugins` — root-owned,
> owned by no package, including two plugins no configuration reads — are now
> consumed by nothing; the repository deploys its own from `zsh/plugins/`.

The installer asks which compositor to configure — `[1] hyprland` (default),
`[2] sway`, `[3] both`. The Hyprland-only payloads (`hypr/animations`,
`hypr/hyprland.lua`, `hypr/hyprlock.conf`, `hypr/hypridle.conf`, the hypr
script roots, `hyprland-session.target`, `hypridle.service`, the wallust
Hyprland hooks) deploy only under `hyprland`/`both`, the `sway/` tree only
under `sway`/`both`; every other shared component (waybar, rofi, wallust,
systemd units, theming, zsh) deploys in all three modes. `WM_SETUP=sway`
never creates `~/.config/hypr`: the script roots land per compositor —
`~/.config/sway/{scripts,UserScripts}` vs
`~/.config/hypr/{scripts,UserScripts}` (both pairs under `both`) — and each
session startup publishes `DOTFILES_SCRIPTS` / `DOTFILES_USERSCRIPTS` to the
user manager before the session target starts, which is how waybar and
swaync resolve the roots in their shared configs. Drive the prompt
non-interactively with `WM_SETUP=hyprland|sway|both`.

The same run asks about the optional **Carla 5.1 audio stack**
(`CARLA_51_SETUP=yes|no`, Enter defaults to yes): declining skips
`pipewire-virtual-sink.service`, `carla-backend.service` and
`~/.SettingsAudio`, and retires those two unit files from
`~/.config/systemd/user/` on re-runs. PipeWire's own per-hardware profiles
(pavucontrol → *Configuration*) and default channel mixing cover basic
playback on any sound system without the stack.

The **host output layout** is configured manually from the TTY where the
setup runs: `sway/conf.d/10-output.conf` ships the commented default block
(directives, examples, no active output — sway auto-arranges). Put the
per-machine block either in that tracked file or, preferred, in
`sway/conf.d/90-host-output.conf` — gitignored and glob-included after the
tracked file, so the host block wins per output while hardware stays out of
git (`nvim ~/.config/sway/conf.d/90-host-output.conf` is all it takes).

Before deploying, the installer checks the **requirements** of the selected
configuration against `command -v`, in three tiers: compositor (`sway` /
`hyprland`, offered only for the selected `WM_SETUP`), session core
(`waybar`, `swaync`, `rofi`, `kitty`, `lsd`, `wallust`, `awww-daemon`, `zsh`,
`nm-applet`, `wl-clipboard`, `cliphist`, the idle managers, plus `carla`
when the stack is selected) and the script toolchain (report-only).
Everything missing is listed once and offered as a single
`pacman -S --needed` batch (`[Y/n]`); packages pacman does not know are
printed as a manual/AUR bucket. The result drives the deploy: a missing
compositor drops its entire configuration (and the run aborts when no
selected compositor is available), a missing core tool skips its config
directory and units — no configuration loads for a tool that is not there —
and script tools only produce a report. Re-run after installing to pull the
missing side in.

After deploying, the installer checks whether your user belongs to the `input`
group, which Waybar's `keyboard-state` module requires in order to read
`/dev/input/event*`. If it does not, it offers to run:

```bash
sudo usermod -a -G input $USER
```

The step is never fatal: decline it, or set `INPUT_GROUP_SETUP=no`, and the
installer only prints the command. Membership is resolved at session start, so
log out and back in (or reboot) afterwards.

The installer also activates the `electrodesktop` sound theme that
`swaync-sound` resolves its ids against. libcanberra reads the theme name from
GSettings, so deploying `sounds/electrodesktop/` alone is not enough:

```bash
gsettings set org.gnome.desktop.sound theme-name 'electrodesktop'
```

This step is never fatal either: without `gsettings` or a reachable D-Bus
session the installer prints the command instead. Check the active theme with
`gsettings get org.gnome.desktop.sound theme-name`.

The installer also asks for the GTK color scheme — dark (`prefer-dark`,
default) or light (`prefer-light`). GTK4 and libadwaita resolve their
light/dark variant from `org.gnome.desktop.interface color-scheme` (their
`prefers-color-scheme` media query), not from `gtk-application-prefer-dark-theme`
in `settings.ini`, which those toolkits ignore; the key is what decides whether
embedded widget styling renders near-white or dark. The answer is mirrored
into `~/.cache/.theme_mode` so `DarkLight.sh` starts toggling from the
installed side. The step is never fatal: EOF or `COLOR_SCHEME_SETUP=no` skips
it, `COLOR_SCHEME_SETUP=dark|light` drives it non-interactively, and without
`gsettings` or a reachable D-Bus session the installer prints the command
instead. Verify with `gsettings get org.gnome.desktop.interface color-scheme`.

Finally, libadwaita (GTK4) has no `settings.ini` override for stylesheets, so
the installer relinks `gtk.css`, `gtk-dark.css` and `assets` from the active
theme in `~/.local/share/themes` into `~/.config/gtk-4.0/`. Those links are
host state (they follow the installed theme), which is why they are gitignored
rather than committed; if the Catppuccin theme is not installed the step is
skipped.

On first run the installer also asks where the Obsidian notes directory lives
(default `~/Documents/notes`) and what the workspace is called (default
`Notes`), then writes both answers to `nvim/lua/user-notes.lua` — gitignored
machine state that `obsidian.nvim` and `markdown-preview.nvim` read instead of
an absolute path or a personal name. Decline with `NVIM_NOTES_SETUP=no`, or
set `NVIM_NOTES_SETUP` to a path and `NVIM_NOTES_WORKSPACE` to a name for a
non-interactive run. The repository does not deploy `nvim/` yet, so the file
is written to both the repository and `~/.config/nvim` whenever those are
separate directories.

### 3. Set up the systemd user units

Step 2 copies `scripts/system/systemd-units/` — the shared services (with
`swayidle` and `hypridle` as the two per-compositor idle managers),
`hyprland-session.target` + `sway-session.target` and the split
`waybar.service.d/` drop-ins — into `~/.config/systemd/user/` and runs
`systemctl --user daemon-reload`. The copy follows the mode: `WM_SETUP=sway`
omits `hyprland-session.target`, `hypridle.service` and
`waybar.service.d/11-hyprland-session.conf`; `CARLA_51_SETUP=no` omits
`pipewire-virtual-sink.service`, `carla-backend.service` and
`waybar.service.d/10-pipewire.conf`. The deployed copies are also
**oriented per mode**: the repository units keep both `WantedBy=` lines (one
tracked unit serves every mode) and the installer rewrites the copies to
declare only the selected compositor's session target, so
`systemctl --user enable` wires exactly one target — no dangling
`…session.target.wants/` for the other. The fragments live in the repository;
the wiring below is per-machine state and is only set up once.

Select WirePlumber as the session manager (Arch does not ship this alias):

```bash
ln -s /usr/lib/systemd/user/wireplumber.service \
      ~/.config/systemd/user/pipewire-session-manager.service
```

Link the stack to its targets — `nm-applet.service` hangs off `waybar.service`,
the session services off their compositor's target (enable only the idle
manager your mode installed):

```bash
systemctl --user enable awww-daemon.service waybar.service \
  wl-paste-cliphist.service nm-applet.service
systemctl --user enable pipewire.service pipewire.socket pipewire-pulse.socket
# WM_SETUP=hyprland|both:
systemctl --user enable hypridle.service
# WM_SETUP=sway|both:
systemctl --user enable swayidle.service
```

If the requirements check skipped a unit in step 2 (its tool is missing on
this host), drop that unit from the commands above — it was not deployed.

The Carla 5.1 pair joins only when it was deployed (`CARLA_51_SETUP=yes`):

```bash
systemctl --user enable pipewire-virtual-sink.service carla-backend.service
```

Declining the stack retires both unit files on installer re-runs; on a
machine that had enabled them earlier, clean up with
`systemctl --user disable --now carla-backend.service pipewire-virtual-sink.service`.
With the units absent, the `waybar.service.d/10-pipewire.conf` drop-in's
`Wants=pipewire-virtual-sink.service` is not deployed either, and the bar
starts normally.

The session target is **started, not enabled**: `hypr/UserConfig/startup.lua`
imports `WAYLAND_DISPLAY` and `XDG_CURRENT_DESKTOP`, then runs
`systemctl --user start hyprland-session.target`, which pulls the services
enabled above (plus the Carla pair when deployed); `graphical-session.target`
(and `swaync.service` with it) arrives through `Requires=`. The sway case
mirrors this: `sway/conf.d/60-autostart.conf` imports the sockets (plus
`SWAYSOCK`) and runs `systemctl --user start
sway-session.target`, whose `WantedBy=sway-session.target` on the shared
services and on `swayidle.service` pulls the same stack — the single `enable`
above wires both targets at once.

Verify:

```bash
systemctl --user is-active hyprland-session.target
systemctl --user list-dependencies hyprland-session.target
```

### 4. Add scripts/bin to PATH

Add to `~/.zshrc` or `~/.bashrc`:

```bash
export PATH="$HOME/.config/dotfiles/scripts/bin:$PATH"
```

`~/.local/bin` receives the deployed CLI helpers (`mgit`,
`launch-virtmanager`, `screensaver-cmatrix`, `sanitize_name`, `settarget`,
`mkt`, `extractPorts`, `rmk`). `~/.local/lib` — the helpers
invoked by Waybar and the systemd units — is deliberately **not** added to
`PATH`.

### 5. Select the Waybar layout and theme

Waybar resolves two entry points in `~/.config/waybar/`, and the repository
ships both as **tracked relative symlinks** — switching layouts or themes is a
one-line operation that never edits a file:

| Entry point | Stock target | Content |
|---|---|---|
| `config` | `configs/[TOP] El3ctr0` | layout (JSONC, comments allowed) |
| `style.css` | `style/[Transparent] Colored Crystal.css` | theme (plain CSS) |

Waybar looks for `config.jsonc` first and falls back to the extensionless
`config`, which is why the repository entry point carries no suffix. Both
links are relative (`configs/…`, `style/…`) and therefore resolve under
either deployment mode: with `MODE=dev` the installer links
`~/.config/waybar` to the repository (repository edits apply live), with
`MODE=prod` it copies the tree and the inner links resolve inside the
deployed copy.

Stock inventory: **31 layouts** in `waybar/configs/` and **42 themes** in
`waybar/style/`. Position must match — the name prefix encodes it (`[TOP]`,
`[BOT]`, `[Left]`, `[Right]`, `[TOP & BOT]`, `[TOP & Left]`, …), so pair a
`[TOP]` layout with a `[TOP]` theme. Sway sessions select
`configs/[Sway] Default`.

Switch and reload:

```bash
cd ~/.config/dotfiles
ln -sfn "configs/[TOP] Default_v5" waybar/config
ln -sfn "style/[Wallust] Chroma Edge.css" waybar/style.css
killall -SIGUSR2 waybar    # reload in place; no compositor restart
```

`-sfn` is mandatory: the existing link targets a directory, and `-n` is what
stops `ln` from creating the new link *inside* it. Quote any path containing
brackets — unquoted, the shell globs it. `SUPER ALT R`
(`scripts/core_hypr/Refresh.sh`) restarts Waybar together with rofi and
SwayNC for a full UI refresh.

Layouts pull the shared module banks — `Modules`, `ModulesCustom`,
`ModulesGroups` and `ModulesWorkspaces`, plus `ModulesVertical` in the six
side layouts — through `$HOME/.config/waybar/…`, so a module tweak applies
to every layout at once. Keep the `$HOME` prefix in those includes: it is
what lets a single layout work under both deployment modes.

**Wallust-aware themes.** 16 of the 42 import the generated palette
(`@import … wallust/colors-waybar.css`) and recolour with the wallpaper:
the `[Wallust]`, `[Wallust Bordered]` and `[Wallust Transparent]` families,
`[WALLUST]` ML4W, `[Dark] Latte-Wallust combined` and its `v2`,
`[Dark] Wallust Obsidian Edge` and both `[Extra] Modern-Combined`
variants. Wallust rewrites that palette on every wallpaper change; it is
generated and gitignored. The remaining 26 themes — including the stock
`[Transparent] Colored Crystal` — declare static hex colours and ignore the
palette entirely.

## 📦 Requirements & Dependencies

The installer's requirements table (step 2) gates compositor and session-core
items and offers batch installs for what it knows. It does not cover every tool
listed below: `fyi`, `swappy`, `brightnessctl`, `playerctl`,
`libcanberra`/`canberra-gtk-play` and `exiftool` are not in that table and are
only needed at runtime. Versions are those installed on the reference host on
2026-12-24; packages not installed there (`sway`, `swaylock`, `swayidle`,
`brightnessctl`, `exiftool`) are listed without a version.

### Core

- **Hyprland** 0.57.2 (Lua API)
- **Waybar** 0.16.0 (status bar)
- **Rofi** 2.1.2 (application launcher)
- **SwayNC** 0.12.7 (notification center)
- **fyi** 1.0.4 (notification client)
- **awww** 0.12.1 (wallpaper daemon, migrated from swww)
- **wallust** 3.5.1 (color extraction)
- **zsh** 5.9.3 (interactive shell; the whole configuration is packaged in `zsh/`)

### Shell (zsh configuration)

- **lsd** 1.2.0 — modern `ls`, used by the `cd` wrapper
- **fd** 10.5.2 — `FZF_DEFAULT_COMMAND` / `FZF_DEFAULT_T_COMMAND` backend
- **wl-copy** (wl-clipboard 2.3.0) — clipboard target for yank/copy widgets
- **zoxide** 0.11.0 — smart `cd` (`eval` guarded, skipped if absent)
- **pyenv** 2.9.1 — Python version manager (`eval` guarded, skipped if absent)

### Scripts

- **grim** 1.5.0 / **slurp** 1.5.0 / **swappy** 1.8.0 — screenshots
- **brightnessctl** — brightness control
- **wpctl** (wireplumber 0.5.21) — volume control
- **playerctl** 2.4.1 — media controls
- **cliphist** 0.7.0 — clipboard history
- **rofi-calc** 2.5.1 — live calculator for rofi (qalculate engine)
- **mpv** 0.42.0 — media playback
- **jq** 1.8.2 — JSON parsing
- **ImageMagick** 7.1.2-38 — wallpaper effects
- **libcanberra** 0.30 (`canberra-gtk-play`) — notification sound playback (SwayNC hook)
- **fzf** 0.76.0 — fuzzy finder (shell integration sourced by `~/.fzf.zsh`)
- **kitty** 0.51.1 — terminal emulator (QuickEdit, screensaver, keybind popup)
- **cmatrix** — idle screensaver (`screensaver-cmatrix.sh`)
- **lua** 5.5.1 (or `luajit`) — keybind dump parsing (`KeyBinds.sh`, `KeyBindsFzf.sh`)
- **rfkill** (util-linux) — wireless toggle (`AirplaneMode.sh`, SwayNC quick toggle)
- **ip** (iproute2) — `NetworkInfo.sh` and `ufw/ufw-config.sh`
- **pactl** (libpulse) — `Volume.sh --follow`
- **curl** — `Weather.sh` fallback
- **python3** + **Playwright** — Weather widget (see the Weather setup note; venv required)
- **ufw** — `ufw/ufw-config.sh` (manual, root-required libvirt bridge helper)

### Optional

- **hyprlock** 0.9.8 — screen lock (Hyprland case; the sway case uses **swaylock**)
- **sway** / **swayidle** / **swaylock** — optional compositor case (`WM_SETUP=sway|both`)
- **xdg-desktop-portal-wlr** — screen-cast portal for the sway session (Hyprland ships its own)
- **cava** 1.0.0 — audio visualizer
- **carla** 2.5.10 — audio routing (5.1 surround; optional stack behind **`CARLA_51_SETUP=yes`**)
- **amdgpu_top** 0.11.5 — AMD GPU metrics
- **exiftool** — music metadata

## 🔀 Sway case — migration matrix

`WM_SETUP=sway|both` deploys `sway/` as a parallel case to `hypr/`. The
repository keeps one set of scripts, one waybar, one rofi and one wallust —
only the compositor layer forks. Session detection in every script and window
rule is `$SWAYSOCK` (present ⇒ sway, absent ⇒ Hyprland). The script **roots
fork with the compositor** (`~/.config/sway/{scripts,UserScripts}` vs
`~/.config/hypr/{scripts,UserScripts}`) while the deployed content stays one
copy of the repository: scripts resolve their own root from their own
location, sway configs bind `$scripts` to the sway pair, and the shared
waybar/swaync configs reach the active pair through
`DOTFILES_SCRIPTS`/`DOTFILES_USERSCRIPTS`, published by each session startup
before the session target starts.

### Migrates one-to-one

| Hyprland source | Sway target | Notes |
|-----------------|-------------|-------|
| `monitors.lua` | `conf.d/10-output.conf` | neutral tracked default: no active block (sway auto-arranges, same as `monitors.lua` `auto`); the per-host block is written by hand from the TTY into the gitignored `conf.d/90-host-output.conf`, included after this file → wins |
| `input.lua` | `conf.d/20-input.conf` | `usx,es` + `grp:win_space_toggle`, repeat 50/300, numlock, touchpad tap/dwt/middle, touchdevice disabled; `follow_mouse=1` and sensitivity `0` are sway defaults |
| `variables.lua` programs | `conf.d/00-variables.conf` | `$menu` stays quoted so the commas of `rofi -modi …` survive command splitting (argsep is quote-aware, `cmd_set` preserves quotes) |
| `general.lua` static colours | `conf.d/30-appearance.conf` | gaps inner 5 / outer 20, pixel border 2; the `33ccffee→00ff99ee` gradient collapses to its first stop (sway borders cannot gradient); `wallust/templates/colors-sway.conf.template` overrides it after each wallust run |
| `keybinds.lua` core binds | `conf.d/40-keybinds.conf` | terminals, menu, filemanager, focus (incl. `cycle next/prev`), resize `±50 px`, workspaces 1–10 with follow (`Shift`) / silent (`Ctrl`), screenshots, lock/power/exit, waybar/rofi/wallpaper scripts, `xkb_switch_layout`, XF86 volume/brightness/media |
| `locked` / `repeating` flags | `--locked` / `--no-repeat` | sway repeats by default: `--locked` for XF86 + F-keys, `--no-repeat` where hypr `repeating=false` |
| special workspace (`magic`) | scratchpad (`$mod+u`/`$mod+Shift+u`) | dropdown terminal: create-on-demand bind + criteria `scratchpad show, move position 17ppt 10ppt` (static size/move ported to `65 ppt` / `17ppt 10ppt`) |
| mouse drag (`mouse:272`) | `--whole-window $mod+button1 move` | pixel borders leave no title bar |
| `window-rules.lua` float/size/center/assign/opacity | `conf.d/50-rules.conf` | every `class` rule gets an `app_id` twin (sway has **no** class↔app_id fallback); title rules are single (PCRE2 like hypr); `negative:(…)` ⇒ `^(?!…).*$`; hypr tags inlined into class criteria |
| `workspace-rules.lua` | `conf.d/50-rules.conf` | `workspace N output HDMI-A-2` for 1–10; non-silent ⇒ `move container to workspace N, workspace number N` (move + follow), silent ⇒ `assign … number N`; persistence 1–6 is waybar-side only |
| `idle_inhibit fullscreen` rules | `conf.d/50-rules.conf` | `inhibit_idle fullscreen` (sway evaluates the condition at runtime); screensaver exception resets to `inhibit_idle none` |
| `startup.lua` | `conf.d/60-autostart.conf` | `dbus-update-activation-environment` + `import-environment` (+ `SWAYSOCK`), `soteria`, `start sway-session.target` |
| `hypridle.conf` | `sway/swayidle.conf` + `swayidle.service` | same timeline: 300 s cmatrix screensaver, 960 s `dpms off`/`on`, `lock`, `before-sleep loginctl lock-session` |
| `hyprlock.conf` | `sway/swaylock.conf` | wallpaper image (`wallpaper_effects/.wallpaper_current`, `scaling=fill`), font, input-field colours mirrored statically |
| `environment.lua` | `sway/session` → `~/.local/bin/sway-session` | portable subset (`XDG_* = sway`); drops `HYPRCURSOR_*`, `QT_QUICK_CONTROLS_STYLE`, `AQ_DRM_DEVICES` |
| `startup.lua` systemd target | `sway-session.target` | shared units carry dual `WantedBy=` in the repository while the installer rewrites each deployed copy to the single selected compositor target; the waybar drop-in split into per-compositor files (`11-hyprland-session.conf` / `12-sway-session.conf`) plus the Carla-only `10-pipewire.conf`; both startups publish `DOTFILES_SCRIPTS`/`DOTFILES_USERSCRIPTS` in the same statement as the target start |
| `[TOP] Default` waybar layout | `configs/[Sway] Default` | only change: `hyprland/workspaces#pacman` → `sway/workspaces#pacman` (icons `focused`/`persistent`/`default`/`urgent`, native scroll/click — no `hyprctl` hooks) |

### Adapted — behaviour differs

- **Opacity**: sway takes one value per window; the active half of hypr's
  `active inactive` pairs is used, the inactive dim is lost (`no_dim` dropped:
  sway does not dim unfocused windows).
- **`$mod+Shift+q`**: hypr calls `KillActiveProcess.sh` (hard `hyprctl`); sway
  uses its native `kill` on the focused view.
- **`$mod+Tab`**: `workspace next/prev` — the hypr bind is monitor-relative
  (`m+1`), identical on this single-output layout.
- **Gestures**: `bindgesture swipe:3:left/right workspace next/prev`; direction
  may need swapping relative to hypr's `workspace_swipe_invert=true`, and
  `workspace_swipe_create_new` has no equivalent (a gesture cannot spawn a new
  workspace beyond the last one).
- **Fullscreen opacity/aspect**: `keep_aspect_ratio` (PiP) dropped — PiP keeps
  float + size `25 ppt` + position + `sticky enable` (hypr `pin`).
- **Portal**: screen sharing under sway requires `xdg-desktop-portal-wlr`;
  `PortalHyprland.sh` stays Hyprland-side.
- **`$mod+e`**: filemanager bind migrates; the duplicate `QuickEdit` bind
  (`$mod+E` opens the Lua config editor) is omitted — QuickEdit is
  hyprctl/Lua-bound and the collision exists in `keybinds.lua` as-is.

### Not migratable — stays Hyprland-only

`decoration` blur/shadow/rounding, animation curves, per-state opacity split,
`dim_inactive`, `cursor:zoom_factor`, `pseudo`/`allfloat`/`togglesplit`/
`splitratio`, groups (only manual `layout tabbed` maps across), the Lua config
API (`hl.*`), hyprlock labels/clock/weather, hyprland `permissions.lua`,
layer-shell rules (rofi blur), `wallpaper*` tag (no rule assigns it),
mpv/soteria `pin`, `suppress_event` (maximize suppression),
`fix-xwayland-drags`, the `hyprland-run` rule, SUPER+RMB drag-resize, and the
hyprctl-bound scripts: `KeyBinds*`, `QuickEdit`, `KillActiveProcess`,
`TouchPad`, `ChangeBlur`, `ChangeLayout`, `Animations`, `GameMode`,
`Reconnect-Monitor`, `PortalHyprland`.

> Not validated on a live sway: the host has no sway toolchain at the time of
> writing, so the config was reviewed against sway/swaylock/swayidle/waybar
> sources and `shellcheck` only — run `sway --validate` (or start sway) on the
> target host to confirm.



## 📐 Conventions

- All scripts use `#!/usr/bin/env bash` (or `zsh` when required)
- Scripts use `set -euo pipefail` where practical; a few helpers omit it (`swaync-sound`, `wl-focused-output`, `NetworkInfo.sh`, `Weather.sh`, `mgit`, `carla-virtual-5.1-sink.sh`, `virtual-5.1-sink.sh`, `UptimeNixOS.sh`)
- Notifications use `fyi` (not `notify-send`)
- Attribution: inspired by JaKooLit (https://github.com/JaKooLit/Hyprland-Dots); maintained by Manu-Bytes

## 🤝 Contributing & Support

<div align="left">
  <h3>Ways to support:</h3>

<p>
    🌟 <b>Star this repository:</b> It helps more people find these dotfiles.<br>
    🐞 <b>Open an issue:</b> Report bugs or suggest new features.
  </p>

<div align="center">
    <p>If these dotfiles were useful, consider supporting their maintenance.</p>
    <table align="center" style="border: none;">
      <tr>
        <td align="center" style="border: none; padding: 20px;">
          <a href="https://tecito.app/manubytes">
            <img src=".github/assets/coffee.svg" alt="Buy Me A Tea" height="80">
            <br><i>Buy me a tea</i>
        </a>
        </td>
        <td align="center" style="border: none; padding: 20px;">
          <img src=".github/assets/EVM.svg" alt="Ethereum Virtual Machine" height="40">
          <br>
          <a href="https://optimistic.etherscan.io/address/0x5447BdD6445Ea43Fd518835cb6c1bEe0b6D8558C" target="_blank" rel="noopener noreferrer">
            <kbd>0x5447BdD6445Ea43Fd518835cb6c1bEe0b6D8558C</kbd><small>📋</small>
          </a>
          <br><small>Supports:</small>
          <br><small>ETH, BSC, Polygon, OPtimism, Arbitrum, Mantle.</small>
        </td>
      </tr>
    </table>
  </div>
</div>

______________________________________________________________________

## 📄 License

This project is licensed under the GNU GPL version 3 or later. Refer to the
[LICENSE](./LICENSE) file for details.

Copyright © 2026 **Manu-bytes**.

Inspired by [JaKooLit's Hyprland dots](https://github.com/JaKooLit/Hyprland-Dots),
rewritten and maintained by **Manu-bytes**.
