-- Oxocarbon — a gray-first, near-black theme that matches the monochrome wallpaper.
-- Palette: base #161616, fg #f2f4f8; accents blue #33b1ff / cyan #3ddbd9 /
-- green #42be65 / magenta #ee5396 / purple #be95ff.
return {
  {
    "nyoom-engineering/oxocarbon.nvim",
    lazy = false,
    priority = 1000,
    -- NOTE: oxocarbon.nvim has no setup() function, so no `opts` here.
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "oxocarbon" },
  },
}
