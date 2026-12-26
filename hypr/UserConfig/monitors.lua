-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Monitor Configuration                                --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- Primary monitor configuration
-- Use `hyprctl monitors` to get monitor names and info
hl.monitor({
	output = "HDMI-A-2", -- Empty string for primary monitor, or specific name (e.g., "HDMI-A-2")
	mode = "1920x1080@60", -- preferred, highres, highrr, or specific resolution (e.g., "1920x1080@144")
	position = "auto", -- auto, or specific position (e.g., "0x0")
	scale = "auto", -- auto, or specific scale (e.g., "1", "1.5")
	transform = 0, -- Rotation: 0, 1, 2, 3 (90° increments), 4-7 (flipped)
	bitdepth = 0, -- Color depth: 0 (default), 8, 10
})

-- Additional monitor examples (uncomment and configure as needed):
-- hl.monitor({
-- output = "HDMI-A-1",
-- mode = "highres@highrr",
-- position = "0x0",
-- scale = "1",
-- })
--
-- hl.monitor({
-- output = "DP-3",
-- mode = "1920x1080@240",
-- position = "auto",
-- scale = "1",
-- })

-- Monitor mirroring example:
-- hl.monitor({
-- output = "DP-2",
-- mode = "preferred",
-- position = "auto",
-- scale = "1",
-- mirror = "HDMI-A-1",
-- })

-- Disable a monitor:
-- hl.monitor({
-- output = "eDP-1",
-- mode = "disable",
-- })
