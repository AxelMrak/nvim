-- lua/plugins/which-key.lua
-- Unified keymap hierarchy for fast navigation
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  init = function()
    vim.o.timeout = true
    vim.o.timeoutlen = 400
  end,
  opts = {
    preset = "modern",
    delay = 200,
    icons = {
      breadcrumb = "»",
      separator = "→",
      group = " ",
      mappings = true,
    },
    win = {
      border = "rounded",
      padding = { 1, 2 },
      title = true,
      title_pos = "center",
    },
    layout = {
      width = { min = 20, max = 50 },
      spacing = 3,
    },
    sort = { "local", "order", "group", "alphanum", "mod" },
    show_help = false,
    show_keys = false,
  },
  config = function(_, opts)
    local wk = require("which-key")
    wk.setup(opts)

    -- ╔════════════════════════════════════════════════════════════════════╗
    -- ║                    MASTER KEYMAP HIERARCHY                        ║
    -- ║  Note: Groups like f/g/d/c/u/x/q are defined by LazyVim           ║
    -- ║  We only add/override specific mappings here                      ║
    -- ╚════════════════════════════════════════════════════════════════════╝
    wk.add({
      -- ══════════════════════════════════════════════════════════════════
      -- CUSTOM GROUPS (not in LazyVim)
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>h", group = "Harpoon", icon = "󱡀 " },
      { "<leader>t", group = "Test", icon = "󰙨 " },
      { "<leader>o", group = "Tasks", icon = " " },
      { "<leader>k", group = "HTTP", icon = "󰖟 " },
      { "<leader>l", group = "LSP", icon = " " },

      -- ══════════════════════════════════════════════════════════════════
      -- QUICK ACCESS (no submenu, instant action)
      -- Snacks handles <leader>e (explorer), <leader><space> (files), <leader>/ (grep) via LazyVim defaults
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>?", "<cmd>WhichKey<cr>", desc = "All Keymaps", icon = "󰋖 " },
      { "<leader>M", function() require("codewindow").toggle_minimap() end, desc = "Minimap", icon = " " },
      { "<leader>p", "<cmd>PasteImage<cr>", desc = "Paste Image", icon = " " },

      -- ══════════════════════════════════════════════════════════════════
      -- [F]IND — Snacks picker handles ff/fg/fb/fr via LazyVim defaults
      -- Only custom/extra pickers defined here
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>fG", function() require("telescope").extensions.live_grep_args.live_grep_args() end, desc = "Grep (args)" },
      { "<leader>fw", "<cmd>Telescope grep_string<cr>", desc = "Word under cursor" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help" },
      { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Keymaps" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Symbols (doc)" },
      { "<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", desc = "Symbols (workspace)" },
      { "<leader>fd", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
      { "<leader>fc", "<cmd>Telescope colorscheme<cr>", desc = "Colorscheme" },
      { "<leader>fy", function() require("telescope").extensions.yank_history.yank_history() end, desc = "Yank History" },

      -- ══════════════════════════════════════════════════════════════════
      -- [G]IT (extending LazyVim's git group)
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>gg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
      { "<leader>gn", "<cmd>Neogit<cr>", desc = "Neogit" },
      { "<leader>gb", "<cmd>Gitsigns toggle_current_line_blame<cr>", desc = "Blame (toggle)" },
      { "<leader>gB", "<cmd>Gitsigns blame_line<cr>", desc = "Blame (popup)" },
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diff View" },
      { "<leader>gD", "<cmd>DiffviewClose<cr>", desc = "Diff Close" },
      { "<leader>gf", "<cmd>DiffviewFileHistory %<cr>", desc = "File History" },
      { "<leader>gF", "<cmd>DiffviewFileHistory<cr>", desc = "Branch History" },
      { "<leader>gl", "<cmd>Telescope git_commits<cr>", desc = "Log (commits)" },
      { "<leader>gs", "<cmd>Telescope git_status<cr>", desc = "Status" },
      { "<leader>gy", function() require("gitlinker").get_buf_range_url("n") end, desc = "Copy Link" },
      { "<leader>gy", function() require("gitlinker").get_buf_range_url("v") end, desc = "Copy Link", mode = "v" },

      -- ══════════════════════════════════════════════════════════════════
      -- [T]EST — Neotest
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>tt", function() require("neotest").run.run() end, desc = "Run Nearest" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run File" },
      { "<leader>ta", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Run All" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Summary" },
      { "<leader>to", function() require("neotest").output_panel.toggle() end, desc = "Output" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop" },
      { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug" },
      { "<leader>tw", function()
          local has_vitest = vim.fn.filereadable("vitest.config.ts") == 1 or vim.fn.filereadable("vite.config.ts") == 1
          if has_vitest then
            require("neotest").run.run({ vitestCommand = "vitest --watch" })
          else
            require("neotest").run.run({ jestCommand = "jest --watch" })
          end
        end, desc = "Watch" },

      -- ══════════════════════════════════════════════════════════════════
      -- [D]EBUG — DAP (extending LazyVim's debug group)
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>dc", function() require("dap").continue() end, desc = "Continue" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Breakpoint (cond)" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step Over" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step Out" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "REPL" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "UI Toggle" },
      { "<leader>dx", function() require("dap").terminate() end, desc = "Terminate" },
      -- Python debug (conditional via autocmd below)
      { "<leader>dp", group = "Python", icon = " " },

      -- ══════════════════════════════════════════════════════════════════
      -- [L]SP — Code Intelligence
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>la", vim.lsp.buf.code_action, desc = "Actions" },
      { "<leader>ld", vim.diagnostic.open_float, desc = "Diagnostic" },
      { "<leader>lf", function() vim.lsp.buf.format({ async = true }) end, desc = "Format" },
      { "<leader>li", "<cmd>LspInfo<cr>", desc = "Info" },
      { "<leader>lr", vim.lsp.buf.rename, desc = "Rename" },
      { "<leader>ls", vim.lsp.buf.signature_help, desc = "Signature" },
      { "<leader>lR", "<cmd>LspRestart<cr>", desc = "Restart" },

      -- ══════════════════════════════════════════════════════════════════
      -- [B]UFFER (extending LazyVim's buffer group)
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>bd", "<cmd>bdelete<cr>", desc = "Delete" },
      { "<leader>bD", "<cmd>%bdelete|edit#|bdelete#<cr>", desc = "Delete Others" },
      { "<leader>bb", "<cmd>Telescope buffers<cr>", desc = "List" },
      -- Direct buffer access 1-9 (hidden from menu)
      { "<leader>1", "<cmd>BufferLineGoToBuffer 1<cr>", desc = "Buffer 1", hidden = true },
      { "<leader>2", "<cmd>BufferLineGoToBuffer 2<cr>", desc = "Buffer 2", hidden = true },
      { "<leader>3", "<cmd>BufferLineGoToBuffer 3<cr>", desc = "Buffer 3", hidden = true },
      { "<leader>4", "<cmd>BufferLineGoToBuffer 4<cr>", desc = "Buffer 4", hidden = true },
      { "<leader>5", "<cmd>BufferLineGoToBuffer 5<cr>", desc = "Buffer 5", hidden = true },
      { "<leader>6", "<cmd>BufferLineGoToBuffer 6<cr>", desc = "Buffer 6", hidden = true },
      { "<leader>7", "<cmd>BufferLineGoToBuffer 7<cr>", desc = "Buffer 7", hidden = true },
      { "<leader>8", "<cmd>BufferLineGoToBuffer 8<cr>", desc = "Buffer 8", hidden = true },
      { "<leader>9", "<cmd>BufferLineGoToBuffer 9<cr>", desc = "Buffer 9", hidden = true },

      -- ══════════════════════════════════════════════════════════════════
      -- [H]ARPOON — Quick File Switching
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>ha", function() require("harpoon"):list():add() end, desc = "Add File" },
      { "<leader>hh", function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, desc = "Menu" },
      { "<leader>h1", function() require("harpoon"):list():select(1) end, desc = "File 1" },
      { "<leader>h2", function() require("harpoon"):list():select(2) end, desc = "File 2" },
      { "<leader>h3", function() require("harpoon"):list():select(3) end, desc = "File 3" },
      { "<leader>h4", function() require("harpoon"):list():select(4) end, desc = "File 4" },
      { "<leader>hn", function() require("harpoon"):list():next() end, desc = "Next" },
      { "<leader>hp", function() require("harpoon"):list():prev() end, desc = "Previous" },

      -- ══════════════════════════════════════════════════════════════════
      -- [X] DIAGNOSTICS — Trouble (extending LazyVim's diagnostics group)
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics" },
      { "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Location List" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix" },
      { "<leader>xs", "<cmd>Trouble symbols toggle<cr>", desc = "Symbols" },

      -- ══════════════════════════════════════════════════════════════════
      -- [O]VERSEER — Tasks
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>oo", "<cmd>OverseerToggle<cr>", desc = "Toggle" },
      { "<leader>or", "<cmd>OverseerRun<cr>", desc = "Run" },
      { "<leader>oc", "<cmd>OverseerRunCmd<cr>", desc = "Run Cmd" },
      { "<leader>oa", "<cmd>OverseerQuickAction<cr>", desc = "Quick Action" },

      -- ══════════════════════════════════════════════════════════════════
      -- [C]ODE — Refactoring & Tools (extending LazyVim's code group)
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>cj", function() require("treesj").toggle() end, desc = "Split/Join" },
      { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason" },
      { "<leader>cl", "<cmd>Lazy<cr>", desc = "Lazy" },

      -- ══════════════════════════════════════════════════════════════════
      -- [Q]UIT / SESSION (extending LazyVim's quit group)
      -- ══════════════════════════════════════════════════════════════════
      { "<leader>qq", "<cmd>qa<cr>", desc = "Quit All" },
      { "<leader>qQ", "<cmd>qa!<cr>", desc = "Quit (force)" },
      { "<leader>qw", "<cmd>wqa<cr>", desc = "Save & Quit" },
    })

    -- ══════════════════════════════════════════════════════════════════
    -- FILETYPE-SPECIFIC KEYMAPS (via autocmd, not ft field)
    -- ══════════════════════════════════════════════════════════════════
    local function setup_ft_keymaps()
      local augroup = vim.api.nvim_create_augroup("WhichKeyFT", { clear = true })

      -- Python debug keymaps
      vim.api.nvim_create_autocmd("FileType", {
        group = augroup,
        pattern = "python",
        callback = function(ev)
          vim.keymap.set("n", "<leader>dpt", function() require("dap-python").test_method() end,
            { buffer = ev.buf, desc = "Test Method" })
          vim.keymap.set("n", "<leader>dpc", function() require("dap-python").test_class() end,
            { buffer = ev.buf, desc = "Test Class" })
          vim.keymap.set("v", "<leader>dps", function() require("dap-python").debug_selection() end,
            { buffer = ev.buf, desc = "Debug Selection" })
        end,
      })

      -- HTTP/Kulala keymaps
      vim.api.nvim_create_autocmd("FileType", {
        group = augroup,
        pattern = "http",
        callback = function(ev)
          local kulala = function(method)
            return function() require("kulala")[method]() end
          end
          vim.keymap.set("n", "<leader>kr", kulala("run"), { buffer = ev.buf, desc = "Run Request" })
          vim.keymap.set("n", "<leader>ka", kulala("run_all"), { buffer = ev.buf, desc = "Run All" })
          vim.keymap.set("n", "<leader>kn", kulala("jump_next"), { buffer = ev.buf, desc = "Next" })
          vim.keymap.set("n", "<leader>kp", kulala("jump_prev"), { buffer = ev.buf, desc = "Prev" })
          vim.keymap.set("n", "<leader>ke", kulala("set_selected_env"), { buffer = ev.buf, desc = "Select Env" })
          vim.keymap.set("n", "<leader>ky", kulala("copy"), { buffer = ev.buf, desc = "Copy cURL" })
        end,
      })

      -- TypeScript organize imports
      vim.api.nvim_create_autocmd("FileType", {
        group = augroup,
        pattern = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
        callback = function(ev)
          vim.keymap.set("n", "<leader>co", "<cmd>VtslsOrganizeImports<cr>",
            { buffer = ev.buf, desc = "Organize Imports" })
        end,
      })

      -- Package.json keymaps
      vim.api.nvim_create_autocmd("BufEnter", {
        group = augroup,
        pattern = "package.json",
        callback = function(ev)
          local pi = function(method)
            return function() require("package-info")[method]() end
          end
          vim.keymap.set("n", "<leader>cps", pi("show"), { buffer = ev.buf, desc = "Show Versions" })
          vim.keymap.set("n", "<leader>cpu", pi("update"), { buffer = ev.buf, desc = "Update" })
          vim.keymap.set("n", "<leader>cpd", pi("delete"), { buffer = ev.buf, desc = "Delete" })
          vim.keymap.set("n", "<leader>cpc", pi("change_version"), { buffer = ev.buf, desc = "Change Version" })
        end,
      })
    end

    setup_ft_keymaps()
  end,
}
