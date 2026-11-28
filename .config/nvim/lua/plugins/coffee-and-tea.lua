return {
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
}