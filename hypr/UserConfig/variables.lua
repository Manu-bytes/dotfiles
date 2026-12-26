-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- General Variables and Layout Settings                --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Basics/Variables/

---------------------
-- MY PROGRAMS     --
---------------------

-- Default applications (used in keybinds and startup)
local terminal = "kitty --single-instance"
local terminal_dev = "env KITTY_INSTANCE_GROUP=Dev kitty --single-instance --instance-group Dev"
local terminal_prod = "env KITTY_INSTANCE_GROUP=Prod kitty --single-instance --instance-group Prod"
local terminal_dropdown = "kitty --class kitty-dropterm"
local menu = "pkill rofi || rofi -show drun -modi drun,filebrowser,run,window"
local fileManager = "dolphin"

-- Export as globals for other modules
_G.terminal = terminal
_G.terminal_dev = terminal_dev
_G.terminal_prod = terminal_prod
_G.terminal_dropdown = terminal_dropdown
_G.menu = menu
_G.fileManager = fileManager
_G.mainMod = "SUPER"

---------------------
-- GENERAL SETTINGS --
---------------------

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 20,
		border_size = 2,
		resize_on_border = true,
		allow_tearing = false,
		layout = "dwindle",
	},
})

---------------------
-- LAYOUTS          --
---------------------

-- Dwindle layout configuration
-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/
-- special_scale_factor was dropped on purpose: deprecated AND inert since
-- Hyprland 0.57.0 (PR #15832 — the scale application was removed from the
-- layout target); special-workspace windows use full cell size now.
hl.config({
	dwindle = {
		preserve_split = true,
	},
})

-- Master layout configuration
-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/
hl.config({
	master = {
		new_status = "master",
		new_on_top = true,
		mfact = 0.5,
	},
})

-- Scrolling layout configuration
-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
hl.config({
	scrolling = {
		fullscreen_on_one_column = true,
	},
})

---------------------
-- MISC SETTINGS    --
---------------------

hl.config({
	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		vrr = 2,
		mouse_move_enables_dpms = false,
		enable_swallow = true,
		swallow_regex = "^(kitty)$",
		focus_on_activate = false,
		initial_workspace_tracking = 0,
		middle_click_paste = false,
	},
})

---------------------
-- BINDS SETTINGS   --
---------------------

hl.config({
	binds = {
		workspace_back_and_forth = false,
		allow_workspace_cycles = true,
		pass_mouse_when_bound = false,
	},
})

---------------------
-- XWAYLAND         --
---------------------

hl.config({
	xwayland = {
		enabled = true,
		force_zero_scaling = true,
	},
})

---------------------
-- RENDER           --
---------------------

hl.config({
	render = {
		direct_scanout = false,
	},
})

---------------------
-- CURSOR           --
---------------------

hl.config({
	cursor = {
		sync_gsettings_theme = true,
		no_hardware_cursors = 2,
		enable_hyprcursor = true,
		warp_on_change_workspace = 2,
		no_warps = true,
	},
})
