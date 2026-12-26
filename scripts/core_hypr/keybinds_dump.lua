#!/usr/bin/env lua
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- keybinds_dump.lua - Hyprland Lua keybind extractor     --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
--
-- Hyprland 0.56.2 configures keybinds through Lua (hl.bind), so the runtime
-- `hyprctl -j binds` only exposes opaque `__lua` dispatchers. This tool loads
-- the real configuration files (variables.lua to resolve globals such as
-- mainMod and the program variables, then keybinds.lua) under a stubbed `hl`
-- API, intercepting every hl.bind() call.
--
-- Each bind is mapped back to its source line via debug.getinfo, so the
-- comment block directly above it becomes its description (Lua comments are
-- not available at runtime otherwise).
--
-- Output: one tab-separated record per bind:
--   <key> \t <mods> \t <command> \t <description>
--
-- Usage: lua keybinds_dump.lua [config_dir]
-- Env:   HYPR_USERCONFIG overrides the default config directory.

local HOME = os.getenv("HOME") or ""
local config_dir = arg[1] or os.getenv("HYPR_USERCONFIG") or (HOME .. "/.config/hypr/UserConfig")

local records = {}

-- --- hl.dsp descriptor factory --------------------------------------------
-- Turns any hl.dsp.* chain into a callable node that records its access path,
-- so hl.dsp.window.close() and hl.dsp.exec_cmd("x") can be rendered as text.
local function make_dsp(path)
  return setmetatable({}, {
    __index = function(_, key)
      local child = (path == "") and tostring(key) or (path .. "." .. tostring(key))
      return make_dsp(child)
    end,
    __call = function(_, ...)
      return { __dsp = path, __args = { ... } }
    end,
    __tostring = function()
      return path
    end,
  })
end

local function render_value(value)
  local value_type = type(value)
  if value_type == "string" or value_type == "number" or value_type == "boolean" then
    return tostring(value)
  elseif value_type == "table" then
    local parts = {}
    for k, v in pairs(value) do
      parts[#parts + 1] = tostring(k) .. "=" .. render_value(v)
    end
    table.sort(parts)
    return "{" .. table.concat(parts, ",") .. "}"
  end
  return tostring(value)
end

local function render_dispatcher(dispatcher)
  local dispatcher_type = type(dispatcher)
  if dispatcher_type == "function" then
    return "lua function"
  elseif dispatcher_type == "table" and dispatcher.__dsp then
    local out = dispatcher.__dsp
    local args = dispatcher.__args or {}
    if #args > 0 then
      local rendered = {}
      for i = 1, #args do
        rendered[i] = render_value(args[i])
      end
      out = out .. " " .. table.concat(rendered, " ")
    end
    return out
  end
  return tostring(dispatcher)
end

-- --- hl stub --------------------------------------------------------------
local hl = setmetatable({
  dsp = make_dsp(""),
  config = function() end,
  bind = function(key, dispatcher)
    local info = debug.getinfo(2, "Sl")
    local source = info and info.source or ""
    if source:sub(1, 1) == "@" then
      source = source:sub(2)
    end
    records[#records + 1] = {
      key = tostring(key),
      dispatcher = dispatcher,
      source = source,
      line = info and info.currentline or 0,
    }
  end,
  dispatch = function() end,
  exec_cmd = function() end,
  get_config = function()
    return 0
  end,
  get_active_workspace = function()
    return nil
  end,
  get_workspace_windows = function()
    return {}
  end,
  get_active_window = function()
    return nil
  end,
  get_windows = function()
    return {}
  end,
}, {
  __index = function()
    return function() end
  end,
})
_G.hl = hl

-- --- load configuration ---------------------------------------------------
local function load_module(name)
  local path = config_dir .. "/" .. name
  local chunk, err = loadfile(path)
  if not chunk then
    io.stderr:write("keybinds_dump: cannot load " .. path .. ": " .. tostring(err) .. "\n")
    os.exit(2)
  end
  chunk()
end

load_module("variables.lua")
load_module("keybinds.lua")

-- --- source comment harvesting --------------------------------------------
local source_cache = {}

local function read_lines(path)
  local handle = io.open(path, "r")
  if not handle then
    return nil
  end
  local lines = {}
  for line in handle:lines() do
    lines[#lines + 1] = line
  end
  handle:close()
  return lines
end

-- Returns the contiguous comment block immediately above `line`, with the
-- leading "--" stripped. Blank lines and section separators terminate it.
local function description_for(source, line)
  if source == "" or line <= 1 then
    return ""
  end
  local lines = source_cache[source]
  if lines == nil then
    lines = read_lines(source) or false
    source_cache[source] = lines
  end
  if lines == false then
    return ""
  end

  local collected = {}
  local index = line - 1
  while index >= 1 do
    local stripped = lines[index]:gsub("^%s+", ""):gsub("%s+$", "")
    if stripped:sub(1, 2) ~= "--" then
      break
    end
    local cleaned = stripped:gsub("^%-%-%s*", "")
    if cleaned ~= "" and cleaned:match("^[%-%s]+$") == nil then
      collected[#collected + 1] = cleaned
    end
    index = index - 1
  end

  if #collected == 0 then
    return ""
  end
  local ordered = {}
  for i = #collected, 1, -1 do
    ordered[#ordered + 1] = collected[i]
  end
  return table.concat(ordered, " ")
end

-- --- emit -----------------------------------------------------------------
-- Splits a chord such as "SUPER + SHIFT + T" into its key ("T") and the
-- modifier list ("SUPER + SHIFT").
local function split_chord(chord)
  local parts = {}
  for token in tostring(chord):gmatch("[^+]+") do
    parts[#parts + 1] = token:gsub("^%s+", ""):gsub("%s+$", "")
  end
  if #parts <= 1 then
    return chord, ""
  end
  local key = parts[#parts]
  local mods = {}
  for i = 1, #parts - 1 do
    mods[#mods + 1] = parts[i]
  end
  return key, table.concat(mods, " + ")
end

for _, record in ipairs(records) do
  local key, mods = split_chord(record.key)
  local description = description_for(record.source, record.line)
  description = description:gsub("[\t\r\n]+", " ")
  io.write(key, "\t", mods, "\t", render_dispatcher(record.dispatcher), "\t", description, "\n")
end
