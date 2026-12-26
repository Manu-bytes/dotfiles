-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Autostart Applications Configuration                 --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

---------------------
-- HYPRLAND START   --
---------------------

-- Initialize DBus and propagate Wayland session vars into the user
-- systemd manager. Without `import-environment`, child units (hypridle,
-- soteria, etc.) launched by hyprland-session.target cannot find their
-- WAYLAND_DISPLAY / XDG_SESSION_ID and crash with EXEC/FAILURE.
hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
end)

---------------------
-- POLKIT           --
---------------------

-- A polkit authentication agent is launched via the dedicated systemd
-- unit `carla-backend.service` (see scripts/system/systemd-units/) when
-- the bin is installed, or remains a direct exec here if not. Currently
-- the only agent available on this host is soteria, which lives under
-- the IDLE block below.

---------------------
-- WALLPAPER        --
---------------------

-- Wallpaper daemon
-- hl.on("hyprland.start", function()
-- 	hl.exec_cmd("awww-daemon --format argb")
-- end)

---------------------
-- IDLE             --
---------------------

-- Hypridle and Soteria stay as direct exec calls. They depend on host
-- state that a systemd user target cannot express yet on this system:
--   * hypridle binary is not installed (TODO: pacman -S hypridle, then
--     add a systemd unit and remove these two lines).
--   * soteria needs XDG_SESSION_ID in its environment, which only the
--     compositor session exposes; propagating it via the user manager's
--     `import-environment` still misses the running session id today.
-- The remainder is orchestrated through `hyprland-session.target`.
hl.on("hyprland.start", function()
	-- hl.exec_cmd("hypridle")
	hl.exec_cmd("~/.cargo/bin/soteria")
end)

---------------------
-- SESSION ORCHESTRATOR --
---------------------

-- Trigger the systemd user target that owns the audio + UI stack.
-- Compositor-level exec_cmd() calls for components already covered by
-- ~/.config/systemd/user/*.service and `WantedBy=hyprland-session.target`
-- are removed: waybar, nm-applet, wl-paste (cliphist), hypridle.
-- Switched services live in scripts/system/systemd-units/.
-- DOTFILES_SCRIPTS/DOTFILES_USERSCRIPTS are set and the target starts in a
-- single exec_cmd (exec runs through a shell, see keybinds.lua:200) so the
-- shared waybar/swaync configs always see the hypr script roots when their
-- units come up.
hl.on("hyprland.start", function()
	hl.exec_cmd("systemctl --user set-environment DOTFILES_SCRIPTS=$HOME/.config/hypr/scripts DOTFILES_USERSCRIPTS=$HOME/.config/hypr/UserScripts && systemctl --user start hyprland-session.target")
end)

---------------------
-- ADDITIONAL APPS  --
---------------------

-- All further compositor-level exec_cmd() calls belong here if they are
-- NOT managed by a unit under scripts/system/systemd-units/.

-- hl.on("hyprland.start", function()
-- 	hl.exec_cmd("blueman-applet")
-- 	hl.exec_cmd("rog-control-center")
-- 	hl.exec_cmd("ags")
-- end)
