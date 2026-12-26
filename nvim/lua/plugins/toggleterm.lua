return {
  "akinsho/toggleterm.nvim",
  config = function()
    require("toggleterm").setup({
      shell = "/bin/zsh",
      direction = "float",
      autochdir = false,
      float_opts = {
        border = "curved",
        width = 90,
        height = 30,
        zindex = 50,
      },
    })
    local function get_file_dir()
      local bufname = vim.api.nvim_buf_get_name(0)
      if bufname == "" then
        return vim.fn.getcwd()
      end
      local dir = vim.fn.fnamemodify(bufname, ":p:h")
      -- Verificamos si el directorio existe para evitar errores
      if vim.fn.isdirectory(dir) == 1 then
        return dir
      end
      return vim.fn.getcwd()
    end
    local function open_term_in_file_dir()
      local dir = get_file_dir()
      -- Usamos TermExec en lugar de tcd para cambiar el directorio
      vim.cmd("ToggleTerm dir=" .. vim.fn.shellescape(dir))
    end
    vim.keymap.set({ "n", "t" }, "<A-t>", open_term_in_file_dir, { desc = "Toggle terminal in file dir" })
  end,
}
