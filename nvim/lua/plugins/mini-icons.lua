return {
  "nvim-mini/mini.icons",
  opts = {
    file = {
      [".go-version"] = { glyph = "", hl = "MiniIconsBlue" },
    },
    filetype = {
      gotmpl = { glyph = "󰟓", hl = "MiniIconsGrey" },
    },
    directory = {
      ["config"] = { glyph = "", hl = "MiniIconsGrey" },
      ["controllers"] = { glyph = "󱫋", hl = "MiniIconsYellow" },
      ["models"] = { glyph = "󱙋", hl = "MiniIconsGreen" },
      ["middlewares"] = { glyph = "󰒄", hl = "MiniIconsRed" },
      ["routes"] = { glyph = "󱂇", hl = "MiniIconsOrange" },
      ["web"] = { glyph = "󰖟", hl = "MiniIconsBlue" },
      ["utils"] = { glyph = "󰦬", hl = "MiniIconsAzure" },
      ["resources"] = { glyph = "", hl = "MiniIconsAzure" },
      ["images"] = { glyph = "󰋹", hl = "MiniIconsPurple" },
      ["schemas"] = { glyph = "", hl = "MiniIconsCyan" },
    },
  },
}
