-- We're passing an env var from kitty, you can print it with:
-- :lua print(vim.env.NEOVIM_MODE)
-- Here we capture the environment variable to make it accessible to neovim
--
-- NOTE: To see all the files modified for skitty-notes just search for "neovim_mode"
vim.g.neovim_mode = vim.env.NEOVIM_MODE or "default"
vim.g.scrollback_mode = vim.env.SCROLLBACK_MODE or "default"
vim.g.simpler_scrollback = vim.env.SIMPLER_SCROLLBACK or "default"
vim.g.scrollback_mode = vim.env.SCROLLBACK_MODE or "default"
vim.g.simpler_scrollback = vim.env.SIMPLER_SCROLLBACK or "default"

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
