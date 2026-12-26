-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- =============================================================================
--                                      Neovim
-- =============================================================================
if not vim.g.neovide then
  vim.opt.termguicolors = true

  -- Namespace SOLO para Visual en buffers de trabajo
  local work_ns = vim.api.nvim_create_namespace("work_buffer_visual")

  -- Definir tu Visual naranja/negro SOLO en este namespace
  vim.api.nvim_set_hl(work_ns, "Visual", { fg = "#000000", bg = "#FFA500", bold = true })

  -- Aplicar el namespace solo a ventanas de código normales
  vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
    callback = function()
      local win = vim.api.nvim_get_current_win()
      local buf = vim.api.nvim_win_get_buf(win)
      local buftype = vim.bo[buf].buftype
      local is_floating = vim.api.nvim_win_get_config(win).relative ~= ""

      -- Solo aplicar en buffers normales y ventanas no flotantes
      if buftype == "" and not is_floating then
        vim.api.nvim_win_set_hl_ns(win, work_ns)
      else
        vim.api.nvim_win_set_hl_ns(win, 0)
      end
    end,
  })

  -- Cursor: en TUI es global por limitación del protocolo terminal.
  -- Usamos guicursor con colores, pero aceptamos que afecta toda la UI.
  vim.opt.guicursor = {
    "n-c:block-Cursor",
    "i-ci:ver20-iCursor",
    "v-ve:block-vCursor",
    "r-cr:hor20-rCursor",
    "o:hor20-Cursor",
    "sm:block-Cursor",
  }

  local function set_global_cursor_colors()
    -- Estos son globales inevitablemente en TUI
    vim.api.nvim_set_hl(0, "Cursor", { bg = "#00CCCC" })
    vim.api.nvim_set_hl(0, "iCursor", { bg = "#ff79c6" })
    vim.api.nvim_set_hl(0, "vCursor", { bg = "#FF0000" })
    vim.api.nvim_set_hl(0, "rCursor", { bg = "#ff79c6" })
  end

  set_global_cursor_colors()

  vim.api.nvim_create_autocmd("ColorScheme", {
    pattern = "*",
    callback = set_global_cursor_colors,
  })

  -- -- Al salir, restaurar cursor de Kitty
  -- vim.api.nvim_create_autocmd("VimLeave", {
  --   callback = function()
  --     io.write("\27]12;#00CCCC\7\27[2 q")
  --   end,
  -- })
end
-- ==================================================================================================
--                               Neovide Settings
-- ==================================================================================================
if vim.g.neovide then
  -- -- Helper function for transparency formatting
  -- local alpha = function()
  --   return string.format("%x", math.floor((255 * vim.g.neovide_normal_opacity) or 0.8))
  -- end
  -- -- g:neovide_opacity should be 0 if you want to unify transparency of content and title bar.
  -- vim.g.neovide_opacity = 0.0
  -- vim.g.neovide_normal_opacity = 0.8
  -- vim.g.neovide_background_color = "#0f1117" .. alpha()

  -- Usamos 'normal_opacity' para controlar la transparencia del editor,
  -- manteniendo la opacidad de las ventanas flotantes y otros elementos.
  vim.g.neovide_normal_opacity = 0.7
  _G.set_neovide_opacity = function(delta)
    -- Asigna el valor actual de la opacidad
    local current_opacity = vim.g.neovide_normal_opacity

    -- Calcula la nueva opacidad (limitada entre 0.0 y 1.0)
    local new_opacity = math.max(0.0, math.min(1.0, current_opacity + delta))

    -- Asigna el nuevo valor, lo que Neovide detecta en runtime.
    vim.g.neovide_normal_opacity = new_opacity

    -- Muestra la opacidad actual
    vim.notify(
      "Neovide Opacity: " .. string.format("%.1f", new_opacity * 100) .. "%",
      vim.log.levels.INFO,
      { title = "Neovide" }
    )
  end
  -- vim.o.guifont = "JetBrainsMono NF Prune:h13.5"
  vim.g.neovide_scale_factor = 1.0

  -- Specific auto-command group for cursor configuration
  vim.api.nvim_create_augroup("NeovideCursorColor", { clear = true })

  -- logic to change the color after any colorscheme is loaded
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = "NeovideCursorColor",
    -- This function is executed EVERY TIME the colorscheme is loaded/changed.
    callback = function()
      -- ⭐ Cursor color settings
      -- Modify Type Cursor mode
      vim.opt.guicursor = "n-c:block-Cursor,v:hor20-vCursor,i-ci:ver20-iCursor,r-cr:hor20-rCursor"

      -- Modify the ‘Cursor’ highlight group for Normal, Visual, Insert mode.
      vim.cmd("hi Cursor guifg=purple guibg=#00CCCC") -- Change to Cyan/Light Blue

      vim.cmd("hi iCursor guifg=NONE guibg=magenta") -- Change to Magenta color in Insert

      vim.cmd("hi rCursor guifg=NONE guibg=magenta") -- Change to Magenta in Replace

      vim.cmd("hi vCursor guifg=NONE guibg=red") -- Change to red color in Visual mode and underscore cursor type
    end,
  })
  -- Namespace para buffers de trabajo
  local work_ns = vim.api.nvim_create_namespace("neovide_work_buffer")

  vim.api.nvim_set_hl(work_ns, "Visual", { fg = "#000000", bg = "#FFA500", bold = true })

  -- Namespace para UI flotante (hereda del tema global)
  -- No definimos nada aquí, usa el namespace 0 (global)
  local function apply_window_highlights()
    local win = vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_win_get_buf(win)
    local buftype = vim.bo[buf].buftype
    local win_config = vim.api.nvim_win_get_config(win)
    local is_floating = win_config.relative ~= ""

    -- Solo aplicar personalizados en buffers normales y ventanas no flotantes
    if buftype == "" and not is_floating then
      vim.api.nvim_win_set_hl_ns(win, work_ns)
    else
      -- UI flotante, terminales, etc. usan el tema global
      vim.api.nvim_win_set_hl_ns(win, 0)
    end
  end

  -- Aplicar al entrar a buffers/ventanas
  vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
    group = vim.api.nvim_create_augroup("NeovideWindowHighlights", { clear = true }),
    callback = apply_window_highlights,
  })

  -- Effects for the transition
  local default_vfx_mode = "pixiedust"
  local insert_vfx_mode = "ripple"
  -- Start default vfx mode
  vim.g.neovide_cursor_vfx_mode = default_vfx_mode

  -- Group of self-commands for VFX effects
  vim.api.nvim_create_augroup("NeovideVFXModes", { clear = true })

  -- 1. Mode Insert
  vim.api.nvim_create_autocmd("InsertEnter", {
    group = "NeovideVFXModes",
    callback = function()
      vim.g.neovide_cursor_vfx_mode = insert_vfx_mode
      vim.g.neovide_cursor_vfx_opacity = 100.00
    end,
  })
  -- 2. Without mode insert return normal mode
  vim.api.nvim_create_autocmd("InsertLeave", {
    group = "NeovideVFXModes",
    callback = function()
      vim.g.neovide_cursor_vfx_mode = default_vfx_mode
      vim.g.neovide_cursor_vfx_opacity = 500.00
    end,
  })
  -- vim.g.experimental_layer_grouping = false
  vim.g.neovide_refresh_rate = 60

  -- Cursor Settings Default
  vim.g.neovide_cursor_animation_length = 0.144
  -- vim.g.neovide_cursor_short_animation_length = 0.05
  vim.g.neovide_cursor_trail_size = 0.89
  -- Cursor Particule
  -- vim.g.neovide_cursor_vfx_mode = "railgun"
  -- vim.g.neovide_cursor_vfx_mode = "torpedo"
  -- vim.g.neovide_cursor_vfx_mode = "pixiedust"
  -- vim.g.neovide_cursor_vfx_mode = "sonicboom"
  -- vim.g.neovide_cursor_vfx_mode = "ripple"
  -- vim.g.neovide_cursor_vfx_mode = "wireframe"
  vim.g.neovide_cursor_vfx_opacity = 500.0
  vim.g.neovide_cursor_vfx_particle_lifetime = 0.8
  -- neovide_cursor_vfx_particle_highlight_lifetime applies to sonicboom, ripple and wireframe, and the rest to neovide_cursor_vfx_particle_lifetime
  --If neovide_cursor_vfx_particle_highlight_lifetime is set to 0 then neovide_cursor_vfx_particle_lifetime is used.
  -- vim.g.neovide_cursor_vfx_particle_highlight_lifetime = 0.2
  vim.g.neovide_cursor_vfx_particle_density = 3.0
  vim.g.neovide_cursor_vfx_particle_speed = 20.0
  -- vim.g.neovide_cursor_vfx_particle_phase = 1.5 --Only railgun
  -- vim.g.neovide_cursor_vfx_particle_curl = 0.5 -- Only railgun
end

-- ==================================================================================================
--                               Set vim.provider
-- ==================================================================================================
-- Disable Node
vim.g.loaded_node_provider = 0
-- Disable Perl
vim.g.loaded_perl_provider = 0
-- Disable Python
vim.g.loaded_python3_provider = 0
-- Disable Ruby
vim.g.loaded_ruby_provider = 0

-- ==================================================================================================
-- Allows the execution of local files such as .nvimrc, .nvim.lua, etc.
-- vim.opt.exrc = true
-- vim.opt.secure = true
-- ==================================================================================================

-- Enable the option to require a Prettier config file
-- If no prettier config file is found, the formatter will not be used
vim.g.lazyvim_prettier_needs_config = false

-- spelling options
vim.opt.spelllang = { "tech", "en", "es" }
