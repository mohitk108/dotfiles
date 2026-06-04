return {
  "vague-theme/vague.nvim",
  lazy = false,
  priority = 999,
  config = function()
    require("vague").setup {
      bold = true,
      italic = true,
      plugins = {
        cmp = {
          match = "bold",
          match_fuzzy = "bold",
        },
        lsp = {
          diagnostic_error = "bold",
          diagnostic_hint = "none",
          diagnostic_warn = "bold",
        },
      },

      on_highlights = function(highights, colors) end,

      colors = {
        bg = "#111112",
        inactiveBg = "#1c1c24",
        fg = "#cdcdcd",
        floatBorder = "#878787",
        line = "#252530",
        comment = "#606079",
        builtin = "#b4d4cf",
        func = "#c48282",
        string = "#e8b589",
        number = "#e0a363",
        property = "#c3c3d5",
        constant = "#aeaed1",
        parameter = "#bb9dbd",
        visual = "#333738",
        error = "#d8647e",
        warning = "#f3be7c",
        hint = "#cdcdcd",
        operator = "#90a0b5",
        keyword = "#6e94b2",
        type = "#9bb4bc",
        search = "#405065",
        plus = "#7fa563",
        delta = "#f3be7c",
      },
    }
    -- vim.cmd "colorscheme vague"
  end,
}
