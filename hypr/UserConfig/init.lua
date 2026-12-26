-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- UserConfig - Module Orchestrator                     --
-- Hyprland 0.56.2 Lua Configuration                   --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- This file loads all configuration modules in the correct order.
-- Module loading order is critical for proper configuration.

-- Core modules (load first)
require("UserConfig.monitors")      -- Display configuration
require("UserConfig.variables")     -- General variables and layout settings
require("UserConfig.input")         -- Input device configuration

-- Visual modules
require("UserConfig.general")       -- General appearance settings
require("UserConfig.decoration")    -- Window decoration and blur
require("UserConfig.animations")    -- Animation curves and transitions

-- Functional modules
require("UserConfig.keybinds")      -- Keyboard and mouse bindings
require("UserConfig.window-rules")  -- Window rules and layer rules
require("UserConfig.workspace-rules") -- Workspace-specific rules

-- System modules
require("UserConfig.environment")   -- Environment variables
require("UserConfig.startup")       -- Autostart applications
require("UserConfig.permissions")   -- Permission management
