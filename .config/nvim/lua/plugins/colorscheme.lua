return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    enabled = false,
    opts = {
      flavour = "mocha",
      transparent_background = true,
      term_colors = true,
    },
  },
  {
    "Gentleman-Programming/gentleman-kanagawa-blur",
    name = "gentleman-kanagawa-blur",
    priority = 1000,
    enabled = false,
    opts = {
      variant = "cute_blur",
    },
  },
  {
    "Alan-TheGentleman/oldworld.nvim",
    lazy = false,
    priority = 1000,
    enabled = false,
    opts = {},
  },
  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    lazy = true,
    enabled = false,
    config = function()
      require("kanagawa").setup({
        compile = false,
        undercurl = true,
        commentStyle = { italic = true },
        functionStyle = {},
        keywordStyle = { italic = true },
        statementStyle = { bold = true },
        typeStyle = {},
        transparent = true,
        dimInactive = false,
        terminalColors = true,
        colors = {
          palette = {},
          theme = {
            wave = {},
            lotus = {},
            dragon = {},
            all = {
              ui = {
                bg_gutter = "none",
                bg_sidebar = "none",
                bg_float = "none",
              },
            },
          },
        },
        overrides = function(colors)
          return {
            LineNr = { bg = "none" },
            NormalFloat = { bg = "none" },
            FloatBorder = { bg = "none" },
            FloatTitle = { bg = "none" },
            TelescopeNormal = { bg = "none" },
            TelescopeBorder = { bg = "none" },
            LspInfoBorder = { bg = "none" },
          }
        end,
        theme = "wave",
        background = {
          dark = "wave",
          light = "lotus",
        },
      })
    end,
  },
  -- Coffee & Tea Review colorscheme
  {
    dir = vim.fn.stdpath("config"),
    name = "coffee-and-tea",
    priority = 1000,
    lazy = false,
    config = function()
      require("colors.coffee-and-tea").setup()
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "coffee-and-tea",
    },
  },
}