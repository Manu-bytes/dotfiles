return {
  {
    "neovim/nvim-lspconfig",
    opts = function()
      local function preview_markdown()
        local file = vim.fn.expand("%")
        local bin_path = vim.fn.expand("$HOME/.local/share/gh/extensions/gh-gfm-preview/gh-gfm-preview")

        -- Ejecutamos el proceso
        local process = vim.system({ bin_path, file }, {
          on_exit = function(obj)
            if obj.code ~= 0 and obj.code ~= 143 then -- 143 es el código normal al matar el proceso
              vim.schedule(function()
                vim.notify("GFM Preview error: " .. (obj.stderr or ""), vim.log.levels.ERROR)
              end)
            end
          end,
        })

        -- Auto-cerrar el proceso al cerrar el buffer
        vim.api.nvim_create_autocmd({ "BufUnload", "BufDelete" }, {
          buffer = vim.api.nvim_get_current_buf(),
          callback = function()
            if process:is_closing() then
              return
            end
            process:kill("sigterm")
            process:wait(500)
          end,
        })
      end

      -- Mapeo de tecla solo para archivos Markdown
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "markdown",
        callback = function()
          vim.keymap.set("n", "<leader>cP", preview_markdown, {
            desc = "GitHub GFM Preview",
            buffer = true,
          })
        end,
      })
    end,
  },
}
