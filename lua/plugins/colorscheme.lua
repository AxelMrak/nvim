return {
  {
    "tiesen243/vercel.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("vercel").setup({
        theme = "dark",
        transparent = false,
        italics = {
          comments = true,
          keywords = true,
          functions = true,
          strings = true,
          variables = true,
          bufferline = false,
        },
        overrides = {
          Normal = { bg = "#000000" },
          NormalFloat = { bg = "#000000" },
          FloatBorder = { bg = "#000000", fg = "#30363d" },
          CursorLine = { bg = "#111111" },
          CursorLineNr = { fg = "#00eaff", bg = "#111111" },
          SignColumn = { bg = "#000000" },
          StatusLine = { bg = "#000000", fg = "#00eaff" },
          StatusLineNC = { bg = "#000000", fg = "#333333" },
          TabLine = { bg = "#000000", fg = "#ffffff" },
          Visual = { bg = "#009dff", fg = "#000000" },
          Search = { bg = "#ffaa00", fg = "#000000" },
          Error = { fg = "#ff3b30", bg = "#000000" },
          WarningMsg = { fg = "#ffaa00", bg = "#000000" },
          DiffAdd = { bg = "#003300" },
          DiffDelete = { bg = "#330000" },
        },
      })
    end,
  },
  {
    "nyoom-engineering/oxocarbon.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.opt.background = "dark"

      vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = "oxocarbon",
        callback = function()
          local p = {
            bg = "#000000",
            fg = "#d0d0d0",
            muted_red = "#d75f5f",
            muted_green = "#87af87",
            muted_blue = "#5f87af",
            muted_yell = "#d8a657",
            muted_cyan = "#5fafaf",
            comment = "#585858",
          }

          vim.api.nvim_set_hl(0, "Normal", { bg = p.bg, fg = p.fg })
          vim.api.nvim_set_hl(0, "NormalFloat", { bg = p.bg })
          vim.api.nvim_set_hl(0, "NormalNC", { bg = p.bg })
          vim.api.nvim_set_hl(0, "SignColumn", { bg = p.bg })
          vim.api.nvim_set_hl(0, "Pmenu", { bg = p.bg })

          vim.api.nvim_set_hl(0, "Function", { fg = p.muted_blue, italic = true })
          vim.api.nvim_set_hl(0, "Constant", { fg = p.muted_yell, bold = true })
          vim.api.nvim_set_hl(0, "Keyword", { fg = p.muted_red, italic = true })
          vim.api.nvim_set_hl(0, "Statement", { fg = p.muted_red, italic = true })
          vim.api.nvim_set_hl(0, "String", { fg = p.muted_green })
          vim.api.nvim_set_hl(0, "Type", { fg = p.muted_cyan })
          vim.api.nvim_set_hl(0, "Comment", { fg = p.comment, italic = true })

          vim.api.nvim_set_hl(0, "DiagnosticError", { fg = p.muted_red, bg = "NONE" })
          vim.api.nvim_set_hl(0, "ErrorMsg", { fg = p.muted_red, bg = "NONE" })
          vim.api.nvim_set_hl(0, "DiagnosticWarn", { fg = p.muted_yell, bg = "NONE" })
          vim.api.nvim_set_hl(0, "DiagnosticInfo", { fg = p.muted_blue, bg = "NONE" })
          vim.api.nvim_set_hl(0, "DiagnosticHint", { fg = p.muted_cyan, bg = "NONE" })

          vim.api.nvim_set_hl(0, "LineNr", { fg = "#333333", bg = p.bg })
          vim.api.nvim_set_hl(0, "CursorLineNr", { fg = p.muted_blue, bg = p.bg, bold = true })
          vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#444444", bg = p.bg })
          vim.api.nvim_set_hl(0, "Visual", { bg = "#223E55" })
        end,
      })

      vim.cmd("colorscheme oxocarbon")
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "oxocarbon",
    },
  },
}
