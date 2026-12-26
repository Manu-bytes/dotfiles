-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Environment Variables Configuration                  --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

---------------------
-- DEFAULT EDITOR   --
---------------------

hl.env("EDITOR", "nvim")

---------------------
-- WAYLAND          --
---------------------

hl.env("CLUTTER_BACKEND", "wayland")
hl.env("GDK_BACKEND", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env(
	"XDG_DATA_DIRS",
	"/usr/local/share/:/usr/share/:"
		.. os.getenv("HOME")
		.. "/.local/share/flatpak/exports/share/:/var/lib/flatpak/exports/share"
)

---------------------
-- QT               --
---------------------

hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QUICK_CONTROLS_STYLE", "org.hyprland.style")

---------------------
-- GTK              --
---------------------

-- xwayland apps scale fix (useful if you are using monitor scaling)
hl.env("GDK_SCALE", "1")

---------------------
-- CURSOR           --
---------------------

-- Hyprcursor settings
-- NOTE: You must have hyprcursor version to activate this.
-- https://wiki.hypr.land/Hypr-Ecosystem/hyprcursor/
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")

---------------------
-- FIREFOX          --
---------------------

hl.env("MOZ_ENABLE_WAYLAND", "1")

---------------------
-- ELECTRON         --
---------------------

-- Electron >28 apps (may help)
hl.env("ELECTRON_ENABLE_FEATURES", "useOzonePlatform")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")

---------------------
-- GO               --
---------------------

hl.env("GODEBUG", "gocache=off")
hl.env("GO_TELEMETRY", "off")

---------------------
-- PIPEWIRE         --
---------------------

-- hl.env("PIPEWIRE_CONFIG_NAME", "client.conf")

---------------------
-- VSYNC AMD        --
---------------------

-- VK_PRESENT_MODE options: fifo|mailbox
hl.env("VK_PRESENT_MODE", "mailbox")

---------------------
-- NVIDIA (commented) --
---------------------

-- Uncomment if using NVIDIA GPU
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("NVD_BACKEND", "direct")

-- To use nvidia as primary renderer (need hyprland >0.45)
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card1")

-- Additional NVIDIA envs (activate with care)
-- hl.env("GBM_BACKEND", "nvidia-drm")
-- hl.env("__NV_PRIME_RENDER_OFFLOAD", "1")
-- hl.env("__VK_LAYER_NV_optimus", "NVIDIA_only")
-- hl.env("WLR_DRM_NO_ATOMIC", "1")

-- For VM and possibly NVIDIA
-- hl.env("LIBGL_ALWAYS_SOFTWARE", "1")  -- Warning: may cause hyprland to crash
-- hl.env("WLR_RENDERER_ALLOW_SOFTWARE", "1")

-- NVIDIA Firefox (for hardware acceleration)
-- hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")
-- hl.env("EGL_PLATFORM", "wayland")
