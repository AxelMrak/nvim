return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
    "hrsh7th/cmp-nvim-lsp",
  },
  config = function()
    local lspconfig = require("lspconfig")
    local mason_lspconfig = require("mason-lspconfig")
    local util = require("lspconfig.util")
    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    -- Enhanced capabilities for better completion
    capabilities.textDocument.completion.completionItem.snippetSupport = true
    capabilities.textDocument.completion.completionItem.resolveSupport = {
      properties = { "documentation", "detail", "additionalTextEdits" },
    }

    local default_document_highlight = vim.lsp.handlers["textDocument/documentHighlight"]
    local function vtsls_document_highlight(err, result, ctx, config)
      if err then
        local message = err.message or ""
        if
          err.code == -32603
          and message:find("TypeScript Server Error", 1, true)
          and message:find("Could not find source file", 1, true)
        then
          -- NOTE: vtsls can request highlights for files removed from the workspace; ignore the transient error
          return
        end
      end
      return default_document_highlight(err, result, ctx, config)
    end

    local on_attach = function(client, bufnr)
      local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { silent = true, buffer = bufnr, desc = "LSP: " .. desc })
      end
      map("n", "gd", function()
        local params = vim.lsp.util.make_position_params()
        vim.lsp.buf_request(bufnr, "textDocument/definition", params, function(err, result)
          if err then
            vim.notify("LSP definition error: " .. (err.message or tostring(err)), vim.log.levels.ERROR)
            return
          end
          if not result or (type(result) == "table" and vim.tbl_isempty(result)) then
            vim.notify("No definition found", vim.log.levels.INFO)
            return
          end
          if type(result) == "table" and #result > 1 then
            local ok, builtin = pcall(require, "telescope.builtin")
            if ok then
              builtin.lsp_definitions()
              return
            end
          end
          local target = (type(result) == "table" and result[1]) and result[1] or result
          vim.lsp.util.jump_to_location(target, "utf-8")
        end)
      end, "Go to Definition")
      map("n", "gr", vim.lsp.buf.references, "Show References")
      map("n", "gD", vim.lsp.buf.declaration, "Go to Declaration")
      map("n", "gI", vim.lsp.buf.implementation, "Go to Implementation")
      map("n", "gt", vim.lsp.buf.type_definition, "Go to Type Definition")
      map("n", "K", vim.lsp.buf.hover, "Show Documentation")
      map("n", "<leader>li", vim.lsp.buf.implementation, "Go to Implementation")
      map("n", "<leader>ls", vim.lsp.buf.signature_help, "Signature Help")
      map("n", "<leader>lr", vim.lsp.buf.rename, "Rename")
      map("n", "<leader>la", vim.lsp.buf.code_action, "Code Actions")
      map("n", "<leader>le", vim.diagnostic.open_float, "Show Line Diagnostics")
      map("n", "<leader>lf", function()
        vim.lsp.buf.format({ async = true })
      end, "Format Document")
      map("v", "<leader>lf", function()
        vim.lsp.buf.format({ async = true })
      end, "Format Selection")
      map("n", "[d", vim.diagnostic.goto_prev, "Previous Diagnostic")
      map("n", "]d", vim.diagnostic.goto_next, "Next Diagnostic")
      map("n", "<leader>ld", vim.diagnostic.setloclist, "Diagnostics List")

      -- Disable formatting for servers where we use external formatters
      if client.name == "ts_ls" or client.name == "tsserver" or client.name == "vtsls" or client.name == "eslint" then
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
      end
    end

    -- Server-specific configurations (only servers you actually use)
    local server_configs = {
      -- === TYPESCRIPT/JAVASCRIPT ===
      vtsls = {
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        single_file_support = false,
        root_dir = function(fname)
          return util.root_pattern("tsconfig.json", "tsconfig.base.json", "package.json", "jsconfig.json")(fname)
            or util.find_git_ancestor(fname)
        end,
        handlers = {
          ["textDocument/documentHighlight"] = vtsls_document_highlight,
        },
        settings = {
          typescript = {
            format = { enable = false },
            preferences = {
              importModuleSpecifierPreference = "non-relative",
            },
            inlayHints = {
              enumMemberValues = true,
              functionLikeReturnTypes = true,
              parameterNames = "all",
              parameterTypes = true,
              propertyDeclarationTypes = true,
              variableTypes = true,
            },
          },
          javascript = {
            inlayHints = { parameterNames = "all" },
          },
          vtsls = {
            tsserver = { maxTsServerMemory = 8192 },
          },
        },
      },

      eslint = {
        filetypes = {
          "javascript",
          "javascriptreact",
          "typescript",
          "typescriptreact",
          "astro",
          "vue",
          "svelte",
        },
        settings = {
          codeAction = {
            disableRuleComment = { enable = true },
            showDocumentation = { enable = true },
          },
          format = { enable = false },
        },
        root_dir = function(fname)
          return util.root_pattern(
            ".eslintrc.js",
            ".eslintrc.cjs",
            ".eslintrc.yaml",
            ".eslintrc.yml",
            ".eslintrc.json",
            "package.json"
          )(fname) or util.find_git_ancestor(fname)
        end,
      },

      -- === PYTHON ===
      pyright = {
        settings = {
          python = {
            analysis = {
              typeCheckingMode = "basic",
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
              autoImportCompletions = true,
              diagnosticSeverityOverrides = {
                reportOptionalMemberAccess = "warning",
                importModuleSpecifierPreference = "non-relative",
              },
            },
          },
        },
      },

      -- === ASTRO ===
      astro = {
        filetypes = { "astro" },
      },

      -- === LUA (for Neovim config) ===
      lua_ls = {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = {
              globals = { "vim", "use", "LazyVim" },
            },
            workspace = {
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false,
            },
            telemetry = { enable = false },
            hint = { enable = true },
          },
        },
      },

      -- === WEB ===
      html = {
        filetypes = { "html", "templ", "htmldjango", "jinja" },
      },

      cssls = {
        settings = {
          css = {
            validate = true,
            lint = { unknownAtRules = "ignore" }, -- For Tailwind @apply, @screen, etc.
          },
          scss = {
            validate = true,
            lint = { unknownAtRules = "ignore" },
          },
        },
      },

      tailwindcss = {
        filetypes = {
          "html",
          "css",
          "scss",
          "javascript",
          "javascriptreact",
          "typescript",
          "typescriptreact",
          "astro",
        },
        settings = {
          tailwindCSS = {
            experimental = {
              classRegex = {
                { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" }, -- cva() support
                { "cx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" }, -- cx() support
                { "cn\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" }, -- cn() support (shadcn)
              },
            },
          },
        },
      },

      emmet_ls = {
        filetypes = {
          "html",
          "css",
          "scss",
          "javascript",
          "javascriptreact",
          "typescript",
          "typescriptreact",
          "astro",
        },
      },

      -- === DATA FORMATS ===
      jsonls = {
        settings = {
          json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
          },
        },
      },

      yamlls = {
        settings = {
          yaml = {
            format = {
              enable = true,
              singleQuote = false,
              bracketSpacing = true,
            },
            schemaStore = {
              enable = false,
              url = "",
            },
            schemas = require("schemastore").yaml.schemas(),
            validate = true,
            hover = true,
            completion = true,
          },
        },
      },

      taplo = {}, -- TOML (pyproject.toml, Cargo.toml, etc.)

      -- === SHELL/INFRA ===
      bashls = {},

      dockerls = {},

      terraformls = {},

      -- === SQL ===
      sqlls = {},

      -- === MARKDOWN ===
      marksman = {},

      -- === GITHUB ACTIONS ===
      gh_actions_ls = {},
    }

    -- Setup mason-lspconfig integration
    mason_lspconfig.setup({
      ensure_installed = vim.tbl_keys(server_configs),
      automatic_installation = true,
    })

    -- Setup handlers for all servers
    local function setup(server_name)
      local ok = pcall(require, "lspconfig.configs." .. server_name)
      if not ok then
        ok = pcall(require, "lspconfig.server_configurations." .. server_name)
      end
      if not ok then
        return
      end

      local opts = {
        on_attach = on_attach,
        capabilities = capabilities,
      }

      if server_configs[server_name] then
        opts = vim.tbl_deep_extend("force", opts, server_configs[server_name])
      end

      lspconfig[server_name].setup(opts)
    end

    if mason_lspconfig.setup_handlers then
      mason_lspconfig.setup_handlers({
        function(server_name)
          setup(server_name)
        end,
      })
    else
      -- NOTE: mason.nvim v2 removed setup_handlers; fallback to manual setup
      local installed = {}
      if mason_lspconfig.get_installed_servers then
        installed = mason_lspconfig.get_installed_servers()
      else
        installed = vim.tbl_keys(server_configs)
      end

      local seen = {}
      for _, server_name in ipairs(installed) do
        setup(server_name)
        seen[server_name] = true
      end
      for server_name in pairs(server_configs) do
        if not seen[server_name] then
          setup(server_name)
        end
      end
    end

    -- Configure diagnostics
    vim.diagnostic.config({
      virtual_text = {
        spacing = 2,
        prefix = "●",
      },
      signs = true,
      underline = true,
      update_in_insert = false,
      severity_sort = true,
      float = {
        focusable = false,
        style = "minimal",
        border = "rounded",
        source = "always",
        header = "",
        prefix = "",
      },
    })

    -- Diagnostic signs
    local signs = { Error = "󰅚 ", Warn = "󰀪 ", Hint = "󰌶 ", Info = " " }
    for type, icon in pairs(signs) do
      local hl = "DiagnosticSign" .. type
      vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
    end
  end,
}
