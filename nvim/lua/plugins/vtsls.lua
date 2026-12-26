return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = {
          settings = {
            typescript = {
              disableAutomaticTypeAcquisition = true,
            },
          },
          on_attach = function(client, buffer)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
            local function_def = require("lazyvim.plugins.lsp").on_attach
            if function_def then
              function_def(client, buffer)
            end
          end,
        },
      },
    },
  },
}
