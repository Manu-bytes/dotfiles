# Scripts

All scripts organized by dependency scope and purpose.

## Directory Structure

```
scripts/
├── core_hypr/         # Essential Hyprland scripts (31)
│   ├── AirplaneMode.sh
│   ├── Animations.sh
│   ├── BrightnessKbd.sh
│   ├── Brightness.sh
│   ├── ChangeBlur.sh
│   ├── ChangeLayout.sh
│   ├── ClipManager.sh
│   ├── GameMode.sh
│   ├── KeyBinds.sh
│   ├── KeyBindsFzf.sh
│   ├── keybinds_dump.lua
│   ├── KillActiveProcess.sh
│   ├── LockScreen.sh
│   ├── MediaCtrl.sh
│   ├── Polkit.sh
│   ├── PortalHyprland.sh
│   ├── QuickEdit.sh
│   ├── Reconnect-Monitor.sh
│   ├── Refresh.sh
│   ├── RefreshNoWaybar.sh
│   ├── screensaver-cmatrix.sh
│   ├── ScreenShot.sh
│   ├── Sounds.sh
│   ├── TouchPad.sh
│   ├── UptimeNixOS.sh
│   ├── Volume.sh
│   ├── WallpaperAutoChange.sh
│   ├── WallpaperEffects.sh
│   ├── WallpaperRandom.sh
│   ├── WallpaperSelect.sh
│   └── WallustSwww.sh
├── user/              # User utility scripts (11)
│   ├── DarkLight.sh
│   ├── PowerMenu.sh
│   ├── RofiBeats.sh
│   ├── RofiCalc.sh
│   ├── RofiEmoji.sh
│   ├── RofiSearch.sh
│   ├── WaybarCava.sh
│   ├── WaybarLayout.sh
│   ├── WaybarStyles.sh
│   ├── Weather/             # submodule (Manu-bytes/Weather): Weather.py + Weather.sh
│   └── ZshChangeTheme.sh
├── system/            # User-invoked system scripts (1)
│   ├── launch-virtmanager.sh
│   └── systemd-units/            # user units -> ~/.config/systemd/user (copied)
├── lib/               # Helpers invoked by other programs (7)
│   ├── NetworkInfo.sh            # waybar widget (per-interface IP; click cycles, tooltip lists all)
│   ├── amdgpu-metrics.sh         # waybar widget
│   ├── carla-virtual-5.1-sink.sh # carla-backend.service
│   ├── notysms                   # SwayNC notification from gammu-smsd RunOnReceive
│   ├── swaync-sound              # SwayNC alert sound selector
│   ├── virtual-5.1-sink.sh       # pipewire-virtual-sink.service
│   └── wl-focused-output         # focused output name (sway first, Hyprland fallback)
├── bin/               # PATH executables
│   ├── mgit
│   ├── sanitize_name
│   ├── settarget
│   ├── mkt
│   ├── extractPorts
│   └── rmk
├── install-symlinks.sh
└── README.md
```

## Classification Rules

- **core_hypr/**: Essential Hyprland scripts — called from keybinds.lua, use `hyprctl` or Hyprland-specific configs
- **user/**: Scripts for external tools (rofi, waybar, playerctl, etc.)
- **system/**: User-invoked system utilities not wired into keybinds — deployed to `~/.local/bin/`
- **lib/**: Helper scripts invoked by other programs (Waybar, systemd, SwayNC) — deployed to `~/.local/lib/`, never on `PATH`
- **bin/**: Executables available system-wide via PATH

## Symlinks

```bash
~/.config/sway/scripts     → scripts/core_hypr/  (WM_SETUP=sway|both)
~/.config/sway/UserScripts → scripts/user/       (WM_SETUP=sway|both)
~/.config/hypr/scripts     → scripts/core_hypr/  (WM_SETUP=hyprland|both)
~/.config/hypr/UserScripts → scripts/user/       (WM_SETUP=hyprland|both)
~/.local/bin/              → scripts/bin/ and scripts/system/ (`.sh` stripped)
~/.local/lib/              → scripts/lib/ (`.sh` stripped, off PATH)
```

## Conventions

- Shebang: `#!/usr/bin/env bash` (or `zsh` when required)
- Error handling: `set -euo pipefail` (some zsh/helper scripts omit it)
- Notifications: `fyi` (not `notify-send`)
- Attribution: inspired by JaKooLit (https://github.com/JaKooLit/Hyprland-Dots); maintained by Manu-Bytes
- fpath directory permissions: directories in the zsh `fpath` chain (`zsh/plugins`, `zsh-completions{,/src}`, `fast-syntax-highlighting`) must stay non-group-writable — `compaudit` flags group-writable dirs and `compinit -i` silently drops them from `fpath`, disabling the vendored completions at runtime. To delete or rename files inside them via `mgit`, apply `chmod g+w` on the directory first and revert with `chmod g-w` afterwards (mgit runs as manu-bytes and needs group write to unlink).
