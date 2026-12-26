-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Window Decoration Configuration                      --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Variables/#decoration

hl.config({
	decoration = {
		rounding = 10,
		rounding_power = 2,

		-- Window opacity settings
		active_opacity = 1.0,
		inactive_opacity = 0.9,
		fullscreen_opacity = 1.0,

		-- Dim inactive windows
		dim_inactive = true,
		dim_strength = 0.1,
		dim_special = 0.8,

		-- Shadow configuration
		shadow = {
			enabled = true,
			range = 3,
			render_power = 1,
			color = "0xee1a1a1a",
			color_inactive = "0xee595959",
		},

		-- Blur configuration
		blur = {
			enabled = true,
			size = 6,
			passes = 2,
			ignore_opacity = true,
			new_optimizations = true,
			special = true,
			popups = true,
			vibrancy = 0.1696,
		},
	},
})

---------------------
-- GROUP SETTINGS   --
---------------------

hl.config({
	group = {
		col = {
			border_active = "rgba(33ccffee)",
		},
		groupbar = {
			col = {
				active = "rgba(00ff99ee)",
			},
		},
	},
})
