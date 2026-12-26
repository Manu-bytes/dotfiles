-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- Keybindings Configuration                            --
-- Hyprland 0.56.2                                     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

-- See https://wiki.hypr.land/Configuring/Basics/Binds/

-- Script directories
local scriptsDir = os.getenv("HOME") .. "/.config/hypr/scripts"
local userScripts = os.getenv("HOME") .. "/.config/hypr/UserScripts"

---------------------
-- CURSOR ZOOM       --
---------------------

local MAX_ZOOM = 3
local MIN_ZOOM = 1
local ZOOM_TOGGLE_FACTOR = 1.5

---@param offset number|nil
---@return nil
local function zoom(offset)
	local current = hl.get_config("cursor.zoom_factor")
	if offset ~= nil then
		current = current + offset
	elseif current ~= MIN_ZOOM then
		current = MIN_ZOOM
	else
		current = ZOOM_TOGGLE_FACTOR
	end
	current = math.max(MIN_ZOOM, math.min(MAX_ZOOM, current))
	hl.config({ cursor = { zoom_factor = current } })
end

---------------------
-- FOCUS CYCLE       --
---------------------

-- Cycle focus to previous window (counterclockwise)
-- Uses get_workspace_windows() to list windows and focus the previous one
local function cycle_prev()
	local ws = hl.get_active_workspace()
	if not ws then
		return
	end

	local windows = hl.get_workspace_windows(ws.id)
	if not windows or #windows == 0 then
		return
	end

	local active = hl.get_active_window()
	if not active then
		return
	end

	-- Find current window index
	local idx = 1
	for i, w in ipairs(windows) do
		if w.address == active.address then
			idx = i
			break
		end
	end

	-- Previous window (wrap around to last)
	local prev = idx - 1
	if prev < 1 then
		prev = #windows
	end

	-- Window-object selector (0.57-safe): string selectors that fail to
	-- match silently resolve to the active window.
	hl.dispatch(hl.dsp.focus({ window = windows[prev] }))
end

---------------------
-- DROPDOWN TERMINAL --
---------------------

-- Quake-style dropdown terminal (replaces pyprland dependency)
-- Uses special workspace + window tags for state tracking
local DROPDOWN_CLASS = "kitty-dropterm"
local ADDR_FILE = "/tmp/dropdown_terminal_addr"

-- Utility: Read the stored address from a file
local function get_terminal_address()
	local file = io.open(ADDR_FILE, "r")
	if not file then
		return nil
	end

	local content = file:read("*l")
	file:close()

	if content then
		-- Return just the address part (split by space if needed)
		local addr = content:match("([^%s]+)")
		return addr
	end
	return nil
end

-- Utility: Save the address to a file
local function save_terminal_address(addr, monitor)
	local file = io.open(ADDR_FILE, "w")
	if file then
		file:write(addr .. " " .. tostring(monitor or "unknown"))
		file:close()
	end
end

-- Retrieve terminal window by address, or fallback to class search
local function get_terminal_window()
	local target_addr = get_terminal_address()
	local clients = hl.get_windows()

	-- Attempt lookup by saved address — verified against the class: window
	-- addresses can be recycled across restarts, so a stale file may point
	-- at an unrelated window (toggling that one would hijack normal windows).
	if target_addr then
		local clean_target = target_addr:gsub("^0x", "")
		for _, client in ipairs(clients) do
			local client_addr = client.address:gsub("^0x", "")
			if client_addr == clean_target and client.class == DROPDOWN_CLASS then
				return client
			end
		end
	end

	-- Fallback: search by class if address is missing or invalid
	for _, client in ipairs(clients) do
		if client.class == DROPDOWN_CLASS then
			-- Save newly found address to file
			local monitor_id = client.monitor or "unknown"
			save_terminal_address(client.address, monitor_id)
			return client
		end
	end

	return nil
end

local function toggle_dropdown()
	local cur_ws = hl.get_active_workspace()
	if not cur_ws then
		return
	end
	local win = get_terminal_window()

	if win then
		-- Window objects everywhere: a string selector that fails to match
		-- silently resolves to the ACTIVE window (the 0.57 failure mode that
		-- was hijacking unrelated windows). Pin uses explicit enable/disable
		-- so the state can never desync from a missed toggle.
		local in_scratchpad = win.workspace
			and win.workspace.name
			and win.workspace.name:find("scratchpad", 1, true) ~= nil

		if in_scratchpad then
			-- In scratchpad → show: move to current, pin, focus
			hl.dispatch(hl.dsp.window.move({ workspace = cur_ws, window = win, follow = true }))
			hl.dispatch(hl.dsp.window.pin({ window = win, action = "enable" }))
			hl.dispatch(hl.dsp.focus({ window = win }))
		elseif win.workspace.id ~= cur_ws.id then
			-- On different workspace/monitor → rehome: unpin, move here, pin, focus
			hl.dispatch(hl.dsp.window.pin({ window = win, action = "disable" }))
			hl.dispatch(hl.dsp.window.move({ workspace = cur_ws, window = win, follow = false }))
			hl.dispatch(hl.dsp.window.pin({ window = win, action = "enable" }))
			hl.dispatch(hl.dsp.focus({ window = win }))
		else
			-- On current workspace → hide: unpin, move to scratchpad
			hl.dispatch(hl.dsp.window.pin({ window = win, action = "disable" }))
			hl.dispatch(hl.dsp.window.move({ workspace = "special:scratchpad", window = win, follow = false }))
		end
		return
	end

	-- No dropterminal exists → spawn (window rules apply automatically)
	hl.exec_cmd(terminal_dropdown)
end

---------------------
-- CORE BINDINGS    --
---------------------

-- Terminal
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))

-- Terminal Production
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal_prod))

-- Terminal Development
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(terminal_dev))

-- Terminal Dropdown (native Lua, no pyprland)
hl.bind(mainMod .. " + SHIFT + Return", toggle_dropdown)

-- Application launcher
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))

-- File manager
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))

-- Close window
hl.bind(mainMod .. " + W", hl.dsp.window.close())

-- Exit Hyprland
hl.bind(
	"CTRL + ALT + Delete",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)

-- Toggle floating
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))

-- Toggle all floating
hl.bind(mainMod .. " + ALT + F", hl.dsp.exec_cmd("hyprctl dispatch workspaceopt allfloat"))

-- Pseudo tiling
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- Toggle split (dwindle only)
hl.bind(mainMod .. " + SHIFT + I", hl.dsp.layout("togglesplit"))

-- Fake fullscreen
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

-- Kill active process
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd(scriptsDir .. "/KillActiveProcess.sh"))

---------------------
-- LAYOUT BINDINGS  --
---------------------

-- Works on either layout (Master or Dwindle)
hl.bind(mainMod .. " + M", hl.dsp.layout("splitratio 0.3"))

---------------------
-- GROUP BINDINGS   --
---------------------

-- Toggle group
hl.bind(mainMod .. " + G", hl.dsp.layout("togglegroup"))

-- Change group active
hl.bind(mainMod .. " + CTRL + Tab", hl.dsp.layout("changegroupactive"))

-- Cycle windows if floating bring to top
hl.bind("ALT + Tab", function()
	hl.dispatch(hl.dsp.window.cycle_next())
	hl.dispatch(hl.dsp.window.bring_to_top())
end)

---------------------
-- FOCUS BINDINGS   --
---------------------

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Focus clockwise/counterclockwise
hl.bind(mainMod .. " + C", hl.dsp.window.cycle_next())
hl.bind(mainMod .. " + SHIFT + C", cycle_prev)

---------------------
-- RESIZE BINDINGS  --
---------------------

-- Resize windows
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }))

---------------------
-- MOVE BINDINGS    --
---------------------

-- Move windows
hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.move({ direction = "d" }))

---------------------
-- WORKSPACE BINDS  --
---------------------

-- Move and Switch workspaces
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	-- Switch workspaces with mainMod + [0-9]
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	-- Move active window to a workspace with mainMod + SHIFT + [0-9]
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = true }))
	-- Move active window to a workspace silently mainMod + CTRL [0-9]
	hl.bind(mainMod .. " + CTRL + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Navigate workspaces with Tab
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Special workspace
hl.bind(mainMod .. " + U", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + U", hl.dsp.window.move({ workspace = "special:magic" }))

---------------------
-- LOCK & POWER     --
---------------------

-- Screen lock
hl.bind("CTRL + ALT + L", hl.dsp.exec_cmd(scriptsDir .. "/LockScreen.sh"))

-- Power menu
hl.bind("CTRL + ALT + P", hl.dsp.exec_cmd(userScripts .. "/PowerMenu.sh"))

---------------------
-- FEATURES/EXTRAS  --
---------------------

-- Keybind browser popup (kitty + fzf)
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd(scriptsDir .. "/KeyBindsFzf.sh"))

-- Refresh waybar, swaync, rofi
hl.bind(mainMod .. " + ALT + R", hl.dsp.exec_cmd(scriptsDir .. "/Refresh.sh"))

-- Emoji menu
hl.bind(mainMod .. " + ALT + E", hl.dsp.exec_cmd(userScripts .. "/RofiEmoji.sh"))

-- Google search using rofi
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(userScripts .. "/RofiSearch.sh"))

-- Toggle blur settings
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(scriptsDir .. "/ChangeBlur.sh"))

-- Toggle animations ON/OFF
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd(scriptsDir .. "/GameMode.sh"))

-- Toggle Master or Dwindle Layout
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd(scriptsDir .. "/ChangeLayout.sh"))

-- Clipboard Manager
hl.bind(mainMod .. " + ALT + V", hl.dsp.exec_cmd(scriptsDir .. "/ClipManager.sh"))

-- SwayNC notification panel
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -t -sw"))

-- Quick Edit Hyprland Settings
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(scriptsDir .. "/QuickEdit.sh"))

-- Online music using rofi
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd(userScripts .. "/RofiBeats.sh"))

-- Select wallpaper to apply
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(scriptsDir .. "/WallpaperSelect.sh"))

-- Wallpaper Effects by imagemagick
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(scriptsDir .. "/WallpaperEffects.sh"))

-- Random wallpapers
hl.bind("CTRL + ALT + Q", hl.dsp.exec_cmd(scriptsDir .. "/WallpaperRandom.sh"))

-- Disable opacity on active window
hl.bind(mainMod .. " + ALT + O", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))

-- Search keybinds via rofi
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.exec_cmd(scriptsDir .. "/KeyBinds.sh"))

-- Hyprland animations menu
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(scriptsDir .. "/Animations.sh"))

---------------------
-- WAYBAR BINDS     --
---------------------

-- Toggle hide/show waybar
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))

-- Waybar Styles Menu
hl.bind(mainMod .. " + CTRL + B", hl.dsp.exec_cmd(userScripts .. "/WaybarStyles.sh"))

-- Waybar Layout Menu
hl.bind(mainMod .. " + ALT + B", hl.dsp.exec_cmd(userScripts .. "/WaybarLayout.sh"))

---------------------
-- SCREENSHOTS      --
---------------------

-- Screenshot keybindings
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(scriptsDir .. "/ScreenShot.sh --now"))
hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.exec_cmd(scriptsDir .. "/ScreenShot.sh --area"))
hl.bind(mainMod .. " + CTRL + Print", hl.dsp.exec_cmd(scriptsDir .. "/ScreenShot.sh --in5"))
hl.bind(mainMod .. " + CTRL + SHIFT + Print", hl.dsp.exec_cmd(scriptsDir .. "/ScreenShot.sh --in10"))
hl.bind("ALT + Print", hl.dsp.exec_cmd(scriptsDir .. "/ScreenShot.sh --active"))

-- Screenshot with swappy
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(scriptsDir .. "/ScreenShot.sh --swappy"))

---------------------
-- MEDIA BINDINGS   --
---------------------

-- Volume control (XF86 keys)
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)

-- Volume control (SUPER + F-keys) — alternative keys for keyboards without XF86
hl.bind(mainMod .. " + F11", hl.dsp.exec_cmd(scriptsDir .. "/Volume.sh --inc"), { locked = true, repeating = true })
hl.bind(mainMod .. " + F10", hl.dsp.exec_cmd(scriptsDir .. "/Volume.sh --dec"), { locked = true, repeating = true })
hl.bind(mainMod .. " + F9", hl.dsp.exec_cmd(scriptsDir .. "/Volume.sh --toggle"), { locked = true })

-- Brightness control
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Media player controls (XF86 keys)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Media player controls (SUPER + F-keys)
hl.bind(mainMod .. " + F8", hl.dsp.exec_cmd(scriptsDir .. "/MediaCtrl.sh --stop"), { locked = true })
hl.bind(mainMod .. " + F7", hl.dsp.exec_cmd(scriptsDir .. "/MediaCtrl.sh --pause"), { locked = true })
hl.bind(mainMod .. " + F6", hl.dsp.exec_cmd(scriptsDir .. "/MediaCtrl.sh --nxt"), { locked = true })
hl.bind(mainMod .. " + F5", hl.dsp.exec_cmd(scriptsDir .. "/MediaCtrl.sh --prv"), { locked = true })

---------------------
-- CUSTOM BINDS     --
---------------------

-- Calculator
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd(userScripts .. "/RofiCalc.sh"))

-- Switch keyboard layout
hl.bind(
	mainMod .. " + ALT + M",
	hl.dsp.exec_cmd("hyprctl switchxkblayout at-translated-set-2-keyboard next"),
	{ locked = true }
)

-- Desktop zoom (native cursor zoom)
hl.bind(mainMod .. " + Z", zoom)
hl.bind(mainMod .. " + period", function()
	zoom(0.5)
end)
hl.bind(mainMod .. " + comma", function()
	zoom(-0.5)
end)
