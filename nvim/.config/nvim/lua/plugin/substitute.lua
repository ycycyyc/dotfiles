return {
  "gbprod/substitute.nvim",
  keys = {
    {
      "<leader>x",
      function()
        require("substitute.exchange").operator()
      end,
    },
    {
      "X",
      function()
        require("substitute.exchange").visual()
      end,
      mode = "x",
    },
  },
  opts = {},
}
