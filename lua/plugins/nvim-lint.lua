return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPost", "BufNewFile", "InsertLeave", "BufWritePost" },
  config = function()
    local lint = require("lint")

    lint.linters_by_ft = {
      -- TypeScript/JavaScript
      javascript = { "eslint_d" },
      typescript = { "eslint_d" },
      javascriptreact = { "eslint_d" },
      typescriptreact = { "eslint_d" },
      astro = { "eslint_d" },

      -- Python (ruff is fast and comprehensive)
      python = { "ruff" },

      -- Django/Jinja templates
      htmldjango = { "djlint" },
      jinja = { "djlint" },

      -- Shell
      sh = { "shellcheck" },
      bash = { "shellcheck" },

      -- Docker
      dockerfile = { "hadolint" },

      -- Data formats
      yaml = { "yamllint" },

      -- Markdown
      markdown = { "markdownlint" },
    }

    -- === LINTER CONFIGURATIONS ===

    local eslint = lint.linters.eslint_d
    if eslint then
      eslint.stdin = true
      eslint.ignore_exitcode = true
      eslint.args = {
        "--format",
        "json",
        "--stdin",
        "--stdin-filename",
        function()
          return vim.api.nvim_buf_get_name(0)
        end,
      }
    end

    local ruff = lint.linters.ruff
    if ruff then
      ruff.stdin = true
      ruff.args = {
        "check",
        "--output-format",
        "json",
        "--stdin-filename",
        function()
          return vim.api.nvim_buf_get_name(0)
        end,
        "-",
      }
    end

    local djlint_linter = lint.linters.djlint
    if djlint_linter then
      djlint_linter.args = {
        "--profile",
        "django",
        "--linter-output-format",
        "{line}:{code}: {message}",
      }
    end

    local shellcheck = lint.linters.shellcheck
    if shellcheck then
      shellcheck.stdin = true
      shellcheck.args = { "--format", "json", "--external-sources", "-" }
    end

    local hadolint = lint.linters.hadolint
    if hadolint then
      hadolint.stdin = true
      hadolint.args = { "--format", "json", "-" }
    end

    local yamllint = lint.linters.yamllint
    if yamllint then
      yamllint.stdin = true
      yamllint.args = { "-f", "parsable", "-" }
    end

    -- Auto lint on events
    local grp = vim.api.nvim_create_augroup("AxelLint", { clear = true })
    vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "InsertLeave", "BufWritePost" }, {
      group = grp,
      callback = function()
        -- Debounce to avoid spamming linters
        vim.defer_fn(function()
          require("lint").try_lint()
        end, 100)
      end,
    })
  end,
}
