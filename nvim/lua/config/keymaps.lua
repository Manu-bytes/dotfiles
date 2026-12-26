-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- controller opacity on neovide
if vim.g.neovide then
  -- Verifica si la función existe antes de mapear
  if _G.set_neovide_opacity then
    -- Aumentar opacidad (ej. en incrementos de 0.1)
    vim.keymap.set("n", "<leader>ta", function()
      _G.set_neovide_opacity(0.1)
    end, { desc = "Increase Neovide Opacity" })

    -- Disminuir opacidad (ej. en decrementos de 0.1)
    vim.keymap.set("n", "<leader>td", function()
      _G.set_neovide_opacity(-0.1)
    end, { desc = "Decrease Neovide Opacity" })
  end
end

-- Yank and quit when using scrollback config by
-- Check if we are in the "scrollback" mode from Kitty
if os.getenv("SIMPLER_SCROLLBACK") == "deeznuts" then
  -- Mode: Scrollback (Fast exit)
  -- Pressing 'q' closes Neovim immediately without saving
  vim.keymap.set("n", "q", "<cmd>q!<cr>", { desc = "Close scrollback" })

  -- Copying logic we discussed before
  vim.keymap.set("v", "y", [["+y<cmd>q!<cr>]], { desc = "Yank selection and quit" })
  vim.keymap.set("n", "y", [["+yy<cmd>q!<cr>]], { desc = "Yank line and quit" })
else
  -- Mode: Normal (Standard LazyVim usage)
  -- Dialog Macro
  vim.keymap.set("n", "q", function()
    local ans = vim.fn.confirm("Iniciar grabación de macro?", "&Sí\n&No")
    if ans == 1 then
      -- Feedkeys is safer here to trigger the native 'q' record behavior
      vim.api.nvim_feedkeys("q", "n", false)
    end
  end, { desc = "Confirm macro recording" })
end

-- Remove keymap short
vim.keymap.del("n", "<leader>sc")
-- vim.o.timeoutlen = 300

-- Add any additional keymaps here
vim.api.nvim_set_keymap("i", "jj", "<ESC>", { noremap = false })

-- Move in mode insert
vim.keymap.set("i", "<C-l>", function()
  vim.api.nvim_input("<Right>")
end, { noremap = true })
vim.keymap.set("i", "<C-h>", function()
  vim.api.nvim_input("<Left>")
end, { noremap = true })

-- Mapeo para ejecutar el divisor de párrafos
vim.keymap.set("n", "<leader>s,", "<cmd>SplitCopy<cr>", { desc = "Split and Copy text (4096 chunks)" })

----- OIL -----
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

----- OBSIDIAN -----
-- vim.keymap.set(
--   "n",
--   "<leader>oc",
--   "<cmd>lua require('obsidian').util.toggle_checkbox()<CR>",
--   { desc = "Obsidian Check Checkbox" }
-- )
vim.keymap.set("n", "<leader>ot", "<CMD>ObsidianTemplate<CR>", { desc = "Insert Obsidian Template" })
vim.keymap.set("n", "<leader>oo", "<CMD>ObsidianOpen<CR>", { desc = "Open in Obsidian App" })
vim.keymap.set("n", "<leader>ob", "<CMD>ObsidianBacklinks<CR>", { desc = "Show ObsidianBacklinks" })
vim.keymap.set("n", "<leader>ol", "<CMD>ObsidianLinks<CR>", { desc = "Show ObsidianLinks" })
vim.keymap.set("n", "<leader>on", "<CMD>ObsidianNew<CR>", { desc = "Create New Note" })
vim.keymap.set("n", "<leader>os", "<CMD>ObsidianSearch<CR>", { desc = "Search Obsidian" })
vim.keymap.set("n", "<leader>oq", "<CMD>ObsidianQuickSwitch<CR>", { desc = "Quick Switch" })
-- New mappings from obsidian.lua
vim.keymap.set("n", "<leader>op", function()
  local function format_number(num)
    local formatted = tostring(math.floor(num))
    local k = string.len(formatted)
    while k > 3 do
      formatted = string.sub(formatted, 1, k - 3) .. "." .. string.sub(formatted, k - 2)
      k = k - 3
    end
    return formatted
  end

  local price = tonumber(vim.fn.input("Enter the price: ")) or 0

  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

  for i, line in ipairs(lines) do
    line = line:gsub("{{PRICE}}", "{{PRICE}}")
    line = line:gsub("{{PRICE}}", format_number(price))

    line = line:gsub("{{PRICE%s*%*%s*(%d+)}}", function(multiplier)
      return format_number(price * tonumber(multiplier))
    end)

    line = line:gsub("{{PRICE%s*%+%s*(%d+)}}", function(add)
      return format_number(price + tonumber(add))
    end)

    line = line:gsub("{{PRICE%s*%-%s*(%d+)}}", function(sub)
      return format_number(price - tonumber(sub))
    end)

    lines[i] = line
  end

  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end, { desc = "Set PRICE and calculate" })
