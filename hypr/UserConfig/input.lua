-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Input Device Configuration                           --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Basics/Input/

hl.config({
	input = {
		kb_layout = "usx,es",
		resolve_binds_by_sym = true,
		kb_options = "grp:win_space_toggle",

		repeat_rate = 50,
		repeat_delay = 300,

		follow_mouse = 1,

		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification

		numlock_by_default = true,
		left_handed = false,

		float_switch_override_focus = false,

		touchpad = {
			disable_while_typing = true,
			natural_scroll = false,
			clickfinger_behavior = false,
			middle_button_emulation = true,
			tap_to_click = true,
			drag_lock = false,
		},

		touchdevice = {
			enabled = false,
		},

		tablet = {
			transform = 0,
			left_handed = false,
		},
	},
	cursor = {
		enable_hyprcursor = true,
		no_hardware_cursors = true,
	},
})

---------------------
-- GESTURES         --
---------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Window-Capture/

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

-- Additional gesture configuration (v0.56+)
hl.config({
	gestures = {
		workspace_swipe_distance = 500,
		workspace_swipe_invert = true,
		workspace_swipe_min_speed_to_force = 30,
		workspace_swipe_cancel_ratio = 0.5,
		workspace_swipe_create_new = true,
		workspace_swipe_forever = true,
	},
})

---------------------
-- PER-DEVICE       --
---------------------

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
-- hl.device({
-- 	name = "epic-mouse-v1",
-- 	sensitivity = -0.5,
-- })
