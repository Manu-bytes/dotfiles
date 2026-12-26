return {
  "mfussenegger/nvim-lint",
  event = "LazyFile",
  opts = {
    events = { "BufWritePost", "BufReadPost", "InsertLeave" }, --"CursorHold"
    -- Define qué linters usar por tipo de archivo
    linters_by_ft = {
      -- Sobrescribe los valores por defecto
      javascript = { "eslint_d" },
      typescript = { "eslint_d" },
      javascriptreact = { "eslint_d" },
      typescriptreact = { "eslint_d" },

      -- (Opcional) Puedes añadir otros tipos de archivo
      -- svelte = { "eslint_d" },
      -- vue = { "eslint_d" },
    },
  },
}
