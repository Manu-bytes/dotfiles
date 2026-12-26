-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
-- Create command to split text into 4096-character chunks and copy to clipboard
-- SplitCopy con prompt de opciones
vim.api.nvim_create_user_command("SplitCopy", function()
  -- 1. Obtener el contenido del buffer
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local content = table.concat(lines, " "):gsub("%s+", " ")
  local total_len = #content

  -- 2. Solicitar el tamaño del bloque (Valor por defecto: 40000)
  vim.ui.input({
    prompt = "Tamaño del bloque (caracteres): ",
    default = "40000",
  }, function(input)
    if not input or input == "" then
      return
    end

    local size = tonumber(input)
    if not size then
      print("Error: El valor debe ser un número.")
      return
    end

    if total_len <= size then
      vim.fn.setreg("+", content)
      print("Todo el texto copiado (" .. total_len .. " chars).")
      return
    end

    for i = 1, total_len, size do
      local chunk = content:sub(i, i + size - 1)
      vim.fn.setreg("+", chunk)

      local current_chunk = math.ceil(i / size)
      local total_chunks = math.ceil(total_len / size)

      vim.api.nvim_command("redraw")
      print(string.format("Copiado: [%d/%d] (%d chars)", current_chunk, total_chunks, #chunk))

      if i + size <= total_len then
        local confirm = vim.fn.input("Enter: Siguiente bloque | 'q': Cancelar -> ")
        if confirm:lower() == "q" then
          print("\nOperación cancelada.")
          break
        end
      else
        print("Finalizado: Todos los bloques han sido copiados.")
      end
    end
  end)
end, { desc = "Split buffer into chunks with custom size" })
