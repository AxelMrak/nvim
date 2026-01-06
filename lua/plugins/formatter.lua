-- lua/plugins/formatter.lua
return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      formatters_by_ft = {
        -- Lua
        lua = { "stylua" },

        -- TypeScript/JavaScript
        typescript = { "prettierd" },
        typescriptreact = { "prettierd" },
        javascript = { "prettierd" },
        javascriptreact = { "prettierd" },

        -- Astro
        astro = { "prettierd" },

        -- Web
        css = { "prettierd" },
        scss = { "prettierd" },
        html = { "prettierd" },

        -- Django/Jinja templates
        htmldjango = { "djlint" },
        jinja = { "djlint" },

        -- Data formats
        json = { "prettierd" },
        yaml = { "prettierd" },
        toml = { "taplo" },

        -- Markdown
        markdown = { "prettierd" },

        -- Python: ruff handles both linting AND formatting (replaces isort+black)
        -- Fallback chain: try ruff first, then isort+black
        python = function(bufnr)
          if require("conform").get_formatter_info("ruff_format", bufnr).available then
            return { "ruff_organize_imports", "ruff_format" }
          else
            return { "isort", "black" }
          end
        end,

        -- Shell
        sh = { "shfmt" },
        bash = { "shfmt" },

        -- SQL
        sql = { "sql_formatter" },
      },

      -- Formatter-specific overrides
      formatters = {
        ruff_format = {
          timeout_ms = 5000,
        },
        ruff_organize_imports = {
          timeout_ms = 3000,
        },
        isort = {
          timeout_ms = 5000,
        },
        black = {
          timeout_ms = 5000,
        },
        djlint = {
          timeout_ms = 5000,
          prepend_args = { "--profile", "django" },
        },
        shfmt = {
          prepend_args = { "-i", "2", "-ci" }, -- 2-space indent, case indent
        },
      },
      -- LazyVim manages format-on-save. Use :LazyExtras to adjust
      -- or set vim.g.autoformat = false to disable globally.
    },
  },
}
