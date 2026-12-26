return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      biome = {
        -- si quieres añadir más opts del server, ponlos aquí
        capabilities = (function()
          local caps = vim.lsp.protocol.make_client_capabilities()
          caps.general.positionEncodings = { "utf-16" }
          return caps
        end)(),
      },
    },
    -- setup = {
    --   biome = function(_, opts)
    --     opts.capabilities = opts.capabilities or vim.lsp.protocol.make_client_capabilities()
    --     opts.capabilities.general.positionEncodings = { "utf-16" }
    --     require("lspconfig").biome.setup(opts)
    --   end,
    -- },
  },
}
