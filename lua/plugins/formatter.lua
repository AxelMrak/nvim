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
        typescript = { "biome" },
        typescriptreact = { "biome" },
        javascript = { "biome" },
        javascriptreact = { "biome" },

        -- Astro
        astro = { "biome" },

        -- Web
        css = { "biome" },
        scss = { "biome" },
        html = { "biome" },

        -- Django/Jinja templates
        htmldjango = { "djlint" },
        jinja = { "djlint" },

        -- Data formats
        json = { "biome" },
        toml = { "taplo" },

        -- Markdown
        markdown = { "biome" },

        -- Python
        python = { "ruff_organize_imports", "ruff_format" },

        -- Shell
        sh = { "shfmt" },
        bash = { "shfmt" },

        -- SQL
        sql = { "sqlfluff" },
      },

      formatters = {
        biome = {
          timeout_ms = 3000,
          prepend_args = { "format", "--stdin-file-path", "$FILENAME" },
        },

        ruff_format = {
          timeout_ms = 5000,
          prepend_args = { "format", "--stdin-filename", "$FILENAME" },
        },
        ruff_organize_imports = {
          timeout_ms = 3000,
          prepend_args = { "check", "--select", "I", "--fix", "--stdin-filename", "$FILENAME" },
        },

        djlint = {
          timeout_ms = 5000,
          prepend_args = { "--profile", "django" },
        },
        shfmt = {
          prepend_args = { "-i", "2", "-ci" },
        },
        sqlfluff = {
          timeout_ms = 5000,
          prepend_args = { "format", "--dialect", "postgres" },
        },
        stylua = {
          timeout_ms = 3000,
        },
        taplo = {
          timeout_ms = 3000,
        },
      },
    },
  },
}
