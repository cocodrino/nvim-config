return {
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = "BufReadPost",
    config = function()
      local rainbow = require "rainbow-delimiters"

      -- El plugin pinta el primer nivel con RainbowDelimiterRed (#cc241d) y
      -- `default = true`, así que un hl_override de NvChad no lo sustituye.
      vim.api.nvim_set_hl(0, "RainbowDelimiterTeal", { fg = "#09deda" })

      require("rainbow-delimiters.setup").setup {
        strategy = {
          [""] = rainbow.strategy["global"],
          vim = rainbow.strategy["local"],
        },
        query = {
          [""] = "rainbow-delimiters",
          lua = "rainbow-blocks",
        },
        priority = {
          [""] = 110,
          lua = 210,
        },
        highlight = {
          "RainbowDelimiterTeal",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan",
        },
      }
    end,
  },
}
