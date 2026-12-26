-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Window Rules Configuration                           --
-- Hyprland 0.56.2 (Lua)                               --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/configuring/core/rules/
-- Props belong in `match`; effects belong beside it.
-- Named rules run before anonymous rules. Within each group,
-- evaluation is top to bottom and the last matching effect wins.
-- Do not add `name` to a rule that must override a later anonymous rule.

-------------------------------
-- BASE TAGS                   --
-------------------------------

-- Browser tags
hl.window_rule({
	match = { class = "^([Ff]irefox|org.mozilla.firefox|[Ff]irefox-esr)$" },
	tag = "+browser",
})
hl.window_rule({
	match = { class = "^(chrome-.+-Default)$" }, -- Chrome PWAs
	tag = "+browser",
})
hl.window_rule({
	match = { class = "^([Mm]icrosoft-edge(-stable|-beta|-dev|-unstable))$" },
	tag = "+browser",
})
hl.window_rule({
	match = { class = "^(zen-alpha)$" },
	tag = "+browser",
})

-- Terminal tags
hl.window_rule({
	match = { class = "^(Alacritty|foot)$" },
	tag = "+terminal",
})

-- Email tags
hl.window_rule({
	match = { class = "^([Tt]hunderbird|org.gnome.Evolution)$" },
	tag = "+email",
})
hl.window_rule({
	match = { class = "^(eu.betterbird.Betterbird)$" },
	tag = "+email",
})

-- Project tags
hl.window_rule({
	match = { class = "^(codium|codium-url-handler|VSCodium)$" },
	tag = "+projects",
})
hl.window_rule({
	match = { class = "^(VSCode|code-url-handler)$" },
	tag = "+projects",
})
hl.window_rule({
	match = { class = "^(jetbrains-.+)$" }, -- JetBrains IDEs
	tag = "+projects",
})

-- Screenshare tags
hl.window_rule({
	match = { class = "^(com.obsproject.Studio)$" },
	tag = "+screenshare",
})

-- IM tags
hl.window_rule({
	match = { class = "^([Dd]iscord|[Ww]ebCord|[Vv]esktop)$" },
	tag = "+im",
})
hl.window_rule({
	match = { class = "^([Ff]erdium)$" },
	tag = "+im",
})
hl.window_rule({
	match = { class = "^([Ww]hatsapp-for-linux)$" },
	tag = "+im",
})
hl.window_rule({
	match = { class = "^(org.telegram.desktop|io.github.tdesktop_x64.TDesktop)$" },
	tag = "+im",
})
hl.window_rule({
	match = { class = "^(teams-for-linux)$" },
	tag = "+im",
})

-- Game tags
hl.window_rule({
	match = { class = "^(gamescope)$" },
	tag = "+games",
})
hl.window_rule({
	match = { class = "^(steam_app_\\d+)$" },
	tag = "+games",
})

-- Gamestore tags
hl.window_rule({
	match = { class = "^([Ss]team)$" },
	tag = "+gamestore",
})
hl.window_rule({
	match = { title = "^([Ll]utris)$" },
	tag = "+gamestore",
})
hl.window_rule({
	match = { class = "^(com.heroicgameslauncher.hgl)$" },
	tag = "+gamestore",
})

-- File manager tags
hl.window_rule({
	match = { class = "^([Tt]hunar|org.gnome.Nautilus|[Pp]cmanfm-qt)$" },
	tag = "+file-manager",
})
hl.window_rule({
	match = { class = "^(app.drey.Warp)$" },
	tag = "+file-manager",
})

-- Multimedia tags
hl.window_rule({
	match = { class = "^([Aa]udacious)$" },
	tag = "+multimedia",
})
hl.window_rule({
	match = { class = "^(org.kde.kdenlive)$" },
	tag = "+multimedia",
})

-- Settings tags
hl.window_rule({
	match = { title = "^(ROG Control)$" },
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^(wihotspot(-gui)?)$" }, -- wifi hotspot
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^([Bb]aobab|org.gnome.[Bb]aobab)$" }, -- Disk usage analyzer
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^(gnome-disks|wihotspot(-gui)?)$" },
	tag = "+settings",
})
hl.window_rule({
	match = { title = "(Kvantum Manager)" },
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^(file-roller|org.gnome.FileRoller)$" }, -- archive manager
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^(nm-applet|nm-connection-editor|blueman-manager)$" },
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol)$" },
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^(nwg-look|qt5ct|qt6ct|[Yy]ad)$" },
	tag = "+settings",
})
hl.window_rule({
	match = { class = "(xdg-desktop-portal-gtk)" },
	tag = "+settings",
})
hl.window_rule({
	match = { class = "^(org.kde.polkit-kde-authentication-agent-1)$" },
	tag = "+settings",
})

-- Viewer tags
hl.window_rule({
	match = { class = "^(gnome-system-monitor|org.gnome.SystemMonitor|io.missioncenter.MissionCenter)$" }, -- system monitor
	tag = "+viewer",
})
hl.window_rule({
	match = { class = "^(evince)$" }, -- document viewer
	tag = "+viewer",
})
hl.window_rule({
	match = { class = "^(eog|org.gnome.Loupe)$" }, -- image viewer
	tag = "+viewer",
})

-- No-opacity tags
hl.window_rule({
	match = { class = "^(org.kde.kdenlive)$" },
	tag = "+no-opacity",
})
hl.window_rule({
	match = { class = "^(com.obsproject.Studio)$" },
	tag = "+no-opacity",
})
hl.window_rule({
	match = { tag = "browser*" },
	tag = "+no-opacity",
})
hl.window_rule({
	match = { tag = "games*" },
	tag = "+no-opacity",
})
hl.window_rule({
	match = { class = "^(kitty|kitty-dropterm|neovide|emulator)$" },
	tag = "+no-opacity",
})

-------------------------------
-- EXCEPTION HANDLING RULES    --
-------------------------------

-- Suppress maximize events. Named, matching the upstream example, so it is
-- applied before anonymous rules. No later rule sets suppress_event.
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Fix XWayland dragging issues
hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

-------------------------------
-- TAG-AGNOSTIC RULES          --
-------------------------------

-- Dropdown terminal (quake-style). Kept intact: float, pin, size and move
-- are static effects of the same match and must not be split.
hl.window_rule({
	match = { class = "^kitty-dropterm$" },
	float = true,
	pin = true,
	size = { "monitor_w * 0.78", "monitor_h * 0.68" },
	move = { "monitor_w * 0.123", "monitor_h * 0.10" },
	animation = "slide",
})

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = { "20", "monitor_h - 120" },
	float = true,
})

-- Android emulator
hl.window_rule({
	match = { class = "^(Emulator)$", title = "^(Android Emulator - .*)$" },
	float = true,
	center = true,
	size = { "monitor_w * 0.2", "monitor_h * 0.8" },
})

-- Waydroid helper embedded window (keymapper + Android viewport): the app
-- creates a fixed-size non-resizable window (emulator_window.py set_resizable(False)),
-- so Hyprland floats it; open it fullscreen manually (F11 toggles it back).
hl.window_rule({
	match = { class = "^com\\.jaoushingan\\.WaydroidHelper\\.KeyMapper\\..*\\.Emulator$" },
	float = true,
})

-- Discord file dialog
hl.window_rule({
	match = { class = "^([Dd]iscord)$", title = "(Open Files)" },
	float = true,
	size = { "monitor_w * 0.7", "monitor_h * 0.7" },
})

-- Keep aspect ratio for PiP
hl.window_rule({
	match = { title = "^(Picture.in.[Pp]icture)$" },
	keep_aspect_ratio = true,
})

-------------------------------
-- WORKSPACE                   --
-------------------------------

-- Move to workspace (visible)
hl.window_rule({
	match = { tag = "email*" },
	workspace = "1",
})
hl.window_rule({
	match = { tag = "projects*" },
	workspace = "2",
})
hl.window_rule({
	match = { tag = "browser*" },
	workspace = "3",
})
hl.window_rule({
	match = { tag = "gamestore*" },
	workspace = "5",
})
hl.window_rule({
	match = { tag = "im*" },
	workspace = "7",
})
hl.window_rule({
	match = { tag = "games*" },
	workspace = "8",
})

-- Move to workspace (silent)
hl.window_rule({
	match = { tag = "screenshare*" },
	workspace = "4 silent",
})
hl.window_rule({
	match = { class = "^(virt-manager)$" },
	workspace = "6 silent",
})
hl.window_rule({
	match = { class = "^(.virt-manager-wrapped)$" },
	workspace = "6 silent",
})
hl.window_rule({
	match = { tag = "multimedia*" },
	workspace = "9 silent",
})

-------------------------------
-- FLOATING                    --
-------------------------------

-- Float settings and viewers
hl.window_rule({
	match = { tag = "settings*" },
	float = true,
})
hl.window_rule({
	match = { tag = "viewer*" },
	float = true,
})
hl.window_rule({
	match = { tag = "wallpaper*" },
	float = true,
})

-- Float specific applications
hl.window_rule({
	match = { class = "([Zz]oom|onedriver|onedriver-launcher)$" },
	float = true,
})
hl.window_rule({
	match = { class = "(org.gnome.Calculator)", title = "(Calculator)" },
	float = true,
})
hl.window_rule({
	match = { class = "^([Qq]alculate-gtk)$" },
	float = true,
})
hl.window_rule({
	match = { class = "^(org.kde.kdenlive)$" },
	float = true,
})
hl.window_rule({
	match = { class = "^([Ff]erdium)$" },
	float = true,
})
hl.window_rule({
	match = { title = "^(Picture.in.[Pp]icture)$" },
	float = true,
})

-- Float popups and dialogs
hl.window_rule({
	match = { class = "(codium|codium-url-handler|VSCodium)", title = "negative:(.*codium.*|.*VSCodium.*)" },
	float = true,
})
hl.window_rule({
	match = { class = "^(com.heroicgameslauncher.hgl)$", title = "negative:(Heroic Games Launcher)" },
	float = true,
})
hl.window_rule({
	match = { class = "^([Ss]team)$", title = "negative:^([Ss]team)$" },
	float = true,
})
hl.window_rule({
	match = { class = "([Tt]hunar)", title = "negative:(.*[Tt]hunar.*)" },
	float = true,
})
hl.window_rule({
	match = { class = "(electron)", title = "(Add Folder to Workspace)" },
	float = true,
})

-- Force float and center to prevent tiling height constraints
hl.window_rule({
	match = { class = "^(neovide)$" },
	float = true,
	center = true,
	size = { "monitor_w * 0.8", "monitor_h * 0.8" },
	workspace = "special:magic",
})

-------------------------------
-- POSITION                    --
-------------------------------

-- Center specific windows
hl.window_rule({
	match = { class = "([Tt]hunar)", title = "negative:(.*[Tt]hunar.*)" },
	center = true,
})
hl.window_rule({
	match = { title = "^(ROG Control)$" },
	center = true,
})
hl.window_rule({
	match = { title = "^(Keybindings)$" },
	center = true,
})
hl.window_rule({
	match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol)$" },
	center = true,
})
hl.window_rule({
	match = { class = "^([Ww]hatsapp-for-linux)$" },
	center = true,
})
hl.window_rule({
	match = { class = "^([Ff]erdium)$" },
	center = true,
})
hl.window_rule({
	match = { class = "^(org.kde.kdenlive)$" },
	center = true,
})

-- Picture-in-Picture positioning
hl.window_rule({
	match = { title = "^(Picture.in.[Pp]icture)$" },
	move = { "monitor_w * 0.738", "monitor_h * 0.048" },
})

-------------------------------
-- SIZE                        --
-------------------------------

-- Set window sizes
hl.window_rule({
	match = { tag = "wallpaper*" },
	size = { "monitor_w * 0.7", "monitor_h * 0.7" },
})
hl.window_rule({
	match = { tag = "settings*" },
	size = { "monitor_w * 0.7", "monitor_h * 0.7" },
})
hl.window_rule({
	match = { class = "^([Ww]hatsapp-for-linux)$" },
	size = { "monitor_w * 0.6", "monitor_h * 0.7" },
})
hl.window_rule({
	match = { class = "^([Ff]erdium)$" },
	size = { "monitor_w * 0.6", "monitor_h * 0.7" },
})
hl.window_rule({
	match = { title = "^(Picture.in.[Pp]icture)$" },
	size = { "monitor_w * 0.25", "monitor_h * 0.25" },
})

-------------------------------
-- OPACITY                     --
-------------------------------

-- Apply opacity to specific window types. The no-opacity exception is last:
-- a window may carry both a category tag and no-opacity*, and the last match wins.
hl.window_rule({
	match = { tag = "projects*" },
	opacity = "1.0 override 1.0 override",
})
hl.window_rule({
	match = { tag = "im*" },
	opacity = "0.94 override 0.86 override",
})
hl.window_rule({
	match = { tag = "multimedia*" },
	opacity = "0.94 override 0.86 override",
})
hl.window_rule({
	match = { tag = "file-manager*" },
	opacity = "0.9 override 0.8 override",
})
hl.window_rule({
	match = { tag = "terminal*" },
	opacity = "0.8 override 0.7 override",
})
hl.window_rule({
	match = { tag = "settings*" },
	opacity = "0.8 override 0.7 override",
})
hl.window_rule({
	match = { tag = "viewer*" },
	opacity = "0.82 override 0.75 override",
})
hl.window_rule({
	match = { class = "^(gedit|org.gnome.TextEditor|mousepad)$" },
	opacity = "0.9 override 0.7 override",
})
hl.window_rule({
	match = { class = "^(deluge)$" },
	opacity = "0.9 override 0.8 override",
})
hl.window_rule({
	match = { class = "^(im.riot.Riot)$" }, -- Element matrix client
	opacity = "0.9 override 0.8 override",
})
hl.window_rule({
	match = { class = "^(seahorse)$" }, -- gnome-keyring gui
	opacity = "0.9 override 0.8 override",
})
hl.window_rule({
	match = { tag = "wallpaper*" },
	opacity = "0.9 override 0.7 override",
})
hl.window_rule({
	match = { tag = "no-opacity*" },
	opacity = "1.0 override 1.0 override",
	no_dim = true,
})

-------------------------------
-- PINNING                     --
-------------------------------

-- Pin is ignored unless the window is also floating.
hl.window_rule({
	match = { title = "^(Picture.in.[Pp]icture)$" },
	pin = true,
})
hl.window_rule({
	match = { class = "^(mpv)$", title = "^(.* - mpv)$" },
	pin = true,
})
hl.window_rule({
	match = { class = "^(gay\\.vaskel\\.soteria)$" },
	pin = true,
})

------------------------------
-- BLUR                       --
------------------------------

-- Disable blur for specific windows
hl.window_rule({
	match = { tag = "games*" },
	no_blur = true,
})
hl.window_rule({
	match = { class = "^(kitty|kitty-dropterm|neovide|emulator)$" },
	no_blur = true,
})
hl.window_rule({
	match = { tag = "browser*" },
	no_blur = true,
})

------------------------------
-- IDLE INHIBIT               --
------------------------------

-- Avoid idle for fullscreen apps
hl.window_rule({
	match = { class = "^(.*)$", fullscreen = true },
	idle_inhibit = "fullscreen",
})
hl.window_rule({
	match = { title = "^(.*)$", fullscreen = true },
	idle_inhibit = "fullscreen",
})

-- Screensaver exception. Anonymous and last so idle_inhibit = "none" wins
-- over the generic fullscreen rules above. A name would force this rule to
-- run first and let those generic rules override it.
hl.window_rule({
	match = {
		class = "^screensaver$",
	},
	fullscreen = true,
	idle_inhibit = "none",
})

------------------------------
-- LAYER RULES                --
------------------------------

-- Blur for rofi
hl.layer_rule({
	match = { namespace = "^rofi$" },
	blur = false,
})
