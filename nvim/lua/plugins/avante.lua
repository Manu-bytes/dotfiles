return {
  "yetone/avante.nvim",
  opts = {
    mode = "agentic",
    provider = "gemini",
    providers = {
      gemini = {
        model = "gemini-3.1-flash-lite-preview",
        timeout = 30000,
        extra_request_body = {
          temperature = 0,
          max_tokens = 4096,
        },
      },
    },
    behaviour = {
      auto_set_keymaps = false,
      auto_suggestions = false,
      auto_approve_tool_permissions = true,
    },
  },
  keys = {
    { "<leader>az", "<cmd>AvanteToggleZenMode<CR>", desc = "Toggle Zen Mode" },
    { "<leader>ad", "<cmd>AvanteToggleDebug<CR>", desc = "Toggle Debug" },
    { "<leader>aB", "<cmd>AvanteAddAllBuffers<CR>", desc = "Add All Buffers" },
    { "<leader>aC", "<cmd>AvanteToggleSelection<CR>", desc = "Toggle Selection" },
    { "<leader>aR", "<cmd>AvanteShowRepoMap<CR>", desc = "Show Repo Map" },
    { "<leader>a?", "<cmd>AvanteModels<CR>", desc = "Select Model" },
  },
  dependencies = {
    { "zbirenbaum/copilot.lua", enabled = false },
  },
}
