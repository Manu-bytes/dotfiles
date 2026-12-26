-- Machine-local notes vault: lua/user-notes.lua is written by
-- install-symlinks.sh (gitignored); without it the vault falls back to a
-- neutral default, so the repository carries no personal paths. The
-- attachments suffix mirrors obsidian's attachments.img_folder setting.
local notes_ok, user_notes = pcall(require, "user-notes")
local notes_dir = ((notes_ok and user_notes.notes_dir) or vim.fn.expand("~/Documents/notes")):gsub("/+$", "")

return {
  "iamcco/markdown-preview.nvim",
  lazy = true,
  config = function()
    vim.cmd([[do FileType]])

    -- Basic behavior settings
    vim.g.mkdp_auto_start = 0
    vim.g.mkdp_auto_close = 1
    vim.g.mkdp_refresh_slow = 0
    vim.g.mkdp_command_for_global = 0
    vim.g.mkdp_open_to_the_world = 0
    vim.g.mkdp_open_ip = ""
    vim.g.mkdp_echo_preview_url = 0

    -- Browser configuration
    vim.g.mkdp_browser = ""
    vim.api.nvim_command([[
      function! OpenMarkdownPreview(url)
        call system("setsid chrome --new-window " . shellescape(a:url) . " >/dev/null 2>&1 &")
      endfunction
    ]])
    vim.g.mkdp_browserfunc = "OpenMarkdownPreview"

    -- Preview options
    vim.g.mkdp_preview_options = {
      mkit = {},
      katex = {},
      uml = {},
      maid = {},
      disable_sync_scroll = 0,
      sync_scroll_type = "middle",
      hide_yaml_meta = 1,
      sequence_diagrams = {},
      flowchart_diagrams = {},
      content_editable = false,
      disable_filename = 0,
      toc = {},
    }

    -- Styling and appearance
    vim.g.mkdp_markdown_css = ""
    vim.g.mkdp_highlight_css = ""
    vim.g.mkdp_page_title = "「${name}」"
    vim.g.mkdp_theme = "dark"

    -- File handling
    vim.g.mkdp_port = ""
    vim.g.mkdp_images_path = notes_dir .. "/attachments/"
    vim.g.mkdp_filetypes = { "markdown" }

    -- Window management
    vim.g.mkdp_combine_preview = 0
    vim.g.mkdp_combine_preview_auto_refresh = 1
  end,
}
