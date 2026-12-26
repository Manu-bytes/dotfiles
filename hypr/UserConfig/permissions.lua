-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Permissions Configuration                            --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- NOTE: Permission changes require a Hyprland restart and are not
-- applied on-the-fly for security reasons.

---------------------
-- PERMISSION SYSTEM --
---------------------

-- Enable permission enforcement (uncomment to enable)
-- hl.config({
-- 	ecosystem = {
-- 		enforce_permissions = true,
-- 	},
-- })

---------------------
-- PERMISSION RULES --
---------------------

-- Screencopy permissions (screen capture)
-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")

-- Plugin permissions
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-- Example permission patterns:
-- hl.permission("<regex>", "<permission>", "allow|deny")
--
-- Available permissions:
-- - screencopy: Screen capture
-- - plugin: Plugin loading
-- - window manipulation: Various window operations
--
-- Common patterns:
-- - /usr/bin/grim
-- - /usr/bin/slurp
-- - /usr/lib/xdg-desktop-portal-hyprland
