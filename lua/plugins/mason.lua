return {
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason" } },
    build = ":MasonUpdate",
    opts = {
      ensure_installed = {
        -- === LSP SERVERS ===
        -- TypeScript/JavaScript
        "vtsls",
        -- Python
        "pyright",
        -- Astro
        "astro-language-server",
        -- Web
        "html-lsp",
        "css-lsp",
        "tailwindcss-language-server",
        "emmet-ls",
        -- Data formats
        "json-lsp",
        "yaml-language-server",
        "taplo", -- TOML (pyproject.toml, etc)
        -- Shell/Infra
        "bash-language-server",
        "docker-language-server",
        "docker-compose-language-service",
        "terraform-ls",
        -- SQL
        "sqlls",
        -- Markdown
        "marksman",
        -- GitHub Actions
        "gh-actions-language-server",

        -- === FORMATTERS ===
        "prettierd", -- JS/TS/CSS/HTML/JSON/YAML/MD
        "stylua", -- Lua
        "black", -- Python
        "isort", -- Python imports
        "ruff", -- Python (fast linter + formatter)
        "djlint", -- Django/Jinja templates
        "shfmt", -- Shell
        "sql-formatter", -- SQL

        -- === LINTERS ===
        "eslint_d", -- JS/TS
        "shellcheck", -- Shell
        "hadolint", -- Dockerfile
        "yamllint", -- YAML
        "markdownlint-cli2", -- Markdown

        -- === DEBUGGERS ===
        "debugpy", -- Python
        "js-debug-adapter", -- JS/TS
      },
    },
    config = function(_, opts)
      require("mason").setup(opts)
      local mr = require("mason-registry")
      mr:on("package:install:success", function()
        vim.defer_fn(function()
          -- trigger FileType event to possibly load this newly installed LSP server
          require("lazy.core.handler.event").trigger({
            event = "FileType",
            buf = vim.api.nvim_get_current_buf(),
          })
        end, 100)
      end)

      local function ensure_installed()
        for _, tool in ipairs(opts.ensure_installed) do
          local p = mr.get_package(tool)
          if not p:is_installed() then
            p:install()
          end
        end
      end

      if mr.refresh then
        mr.refresh(ensure_installed)
      else
        ensure_installed()
      end
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason.nvim" },
    opts = {
      handlers = {},
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason.nvim" },
    opts = {
      auto_update = true,
      run_on_start = true,
      start_delay = 3000,
      debounce_hours = 5,
    },
  },
}
