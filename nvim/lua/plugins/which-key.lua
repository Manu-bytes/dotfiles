local wk = require("which-key")

wk.add({
  { "<leader>sc", group = "sc-im", icon = "󱎏 " },
  { "<leader>scc", "<cmd>lua require('sc-im').open_in_scim()<cr>", desc = "Open table in sc-im", mode = "n" },
  {
    "<leader>scl",
    "<cmd>lua require('sc-im').open_in_scim(true)<cr>",
    desc = "Open table in sc-im (with headers)",
    mode = "n",
  },
  {
    "<leader>scp",
    "<cmd>lua require('sc-im').open_in_scim(false)<cr>",
    desc = "Open plain table in sc-im",
    mode = "n",
  },
  { "<leader>sct", "<cmd>lua require('sc-im').toggle(true)<cr>", desc = "Toggle sc-im link format", mode = "n" },
  { "<leader>scr", "<cmd>lua require('sc-im').rename()<cr>", desc = "Rename linked sc-im file", mode = "n" },
  { "<leader>scu", "<cmd>lua require('sc-im').update()<cr>", desc = "Recalculate Markdown table", mode = "n" },
  {
    "<leader>scU",
    "<cmd>lua require('sc-im').update(true)<cr>",
    desc = "Update sc file and Markdown table",
    mode = "n",
  },
  -- Mapeo en modo terminal:
  vim.api.nvim_set_keymap(
    "t",
    "<leader>x",
    [[<C-\><C-n>:lua require('sc-im').close()<CR>]],
    { noremap = true, silent = true }
  ),
})

wk.add({
  { "<leader>o", group = "Obsidian", icon = " " },
})

wk.add({
  { "<leader>a", group = "AI", icon = "󱤓 " },
})

return {}
