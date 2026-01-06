-- lua/plugins/neotest.lua
--
-- Unified testing setup for Neovim using Neotest.
-- It includes conditional adapters for major JavaScript/TypeScript test runners
-- and integrates with nvim-dap for debugging.

-- Helper function to check for the existence of files/patterns upward from the current directory.
local function exists_any(patterns)
  local found = vim.fs.find(patterns, { upward = true, limit = 1 })
  return not vim.tbl_isempty(found)
end

-- Helper to read and decode package.json, returns nil if not found or invalid.
local function get_package_json()
  local pj_path = vim.fs.find({ "package.json" }, { upward = true, limit = 1 })[1]
  if not pj_path then
    return nil
  end
  local file = io.open(pj_path, "r")
  if not file then
    return nil
  end
  local content = file:read("*a")
  file:close()
  local ok, pj = pcall(vim.fn.json_decode, content)
  if ok then
    return pj
  end
  return nil
end

return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "nvim-treesitter/nvim-treesitter",
    "antoinemadec/FixCursorHold.nvim",
    "mfussenegger/nvim-dap",
    "rcarriga/nvim-dap-ui",
    -- JavaScript/TypeScript
    "mxsdev/nvim-dap-vscode-js",
    "marilari88/neotest-vitest",
    "nvim-neotest/neotest-jest",
    "thenbe/neotest-playwright",
    "arthur944/neotest-bun",
    -- Python
    "nvim-neotest/neotest-python",
  },
  keys = function()
    local has_vitest = exists_any({ "vitest.config.ts", "vitest.config.js", "vite.config.ts", "vite.config.js" })

    local pj = get_package_json()
    local has_jest_config = exists_any({ "jest.config.js", "jest.config.ts", "jest.preset.js", "jest.preset.ts" })
    local has_jest_dependency = pj and ((pj.dependencies and pj.dependencies.jest) or (pj.devDependencies and pj.devDependencies.jest))
    local has_jest_script = pj and pj.scripts and pj.scripts.test and pj.scripts.test == "jest"
    local has_jest = has_jest_config or has_jest_dependency or has_jest_script

    local watch_key = {
      "<leader>tw",
      function()
        -- Prioritize Vitest for watch mode if available in the project.
        if has_vitest then
          require("neotest").run.run({ vitestCommand = "vitest --watch" })
        elseif has_jest then
          require("neotest").run.run({ jestCommand = "jest --watch" })
        else
          vim.notify("No supported test runner with watch mode found (Vitest or Jest).", vim.log.levels.WARN)
        end
      end,
      desc = "Test: Watch Runner",
    }

    return {
      { "<leader>tn", function() require("neotest").run.run() end, desc = "Test: Nearest" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Test: File" },
      { "<leader>ta", function() require("neotest").run.run(vim.loop.cwd()) end, desc = "Test: All (CWD)" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test: Summary Toggle" },
      { "<leader>to", function() require("neotest").output_panel.toggle() end, desc = "Test: Output Panel Toggle" },
      { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Test: Debug Nearest" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Test: Stop" },
      watch_key,
    }
  end,
  config = function()
    -- NOTE: Ensure you have the javascript parser installed for treesitter.
    -- You can install it with `:TSInstall javascript`.
    -- For React projects, you might also need `:TSInstall tsx` and `:TSInstall typescript`.

    local pj = get_package_json()
    local adapters = {}

    -- === PYTHON (pytest) ===
    if exists_any({ "pytest.ini", "pyproject.toml", "setup.py", "setup.cfg", "conftest.py" }) then
      table.insert(adapters, require("neotest-python")({
        dap = { justMyCode = false }, -- Debug into libraries
        runner = "pytest",
        python = function()
          -- Try to find project's venv python
          local venv = vim.fn.getcwd() .. "/.venv/bin/python"
          if vim.fn.executable(venv) == 1 then
            return venv
          end
          return "python"
        end,
      }))
    end

    -- === JAVASCRIPT/TYPESCRIPT ===
    if exists_any({ "vitest.config.ts", "vitest.config.js", "vite.config.ts", "vite.config.js" }) then
      table.insert(adapters, require("neotest-vitest")({
        filter_dir = function(name)
          return name == "node_modules" or name == "dist"
        end,
      }))
    end

    -- Jest detection
    local has_jest_config = exists_any({ "jest.config.js", "jest.config.ts", "jest.preset.js", "jest.preset.ts", "jest-e2e.config.js", "jest-e2e.config.ts" })
    local has_jest_dependency = pj and ((pj.dependencies and pj.dependencies.jest) or (pj.devDependencies and pj.devDependencies.jest))
    local has_jest_script = pj and pj.scripts and pj.scripts.test and pj.scripts.test == "jest"

    if has_jest_config or has_jest_dependency or has_jest_script then
      table.insert(adapters, require("neotest-jest")({
        jestCommand = require("neotest-jest.jest-util").getJestCommand(vim.fn.expand("%:p:h")),
        -- For monorepos, this logic finds the closest jest config and cwd.
        jestConfigFile = function(file)
          local path = vim.fs.find({ "jest.config.ts", "jest.config.js" }, { upward = true, path = file, limit = 1 })
          return #path > 0 and path[1] or nil
        end,
        cwd = function(file)
          local config_file = vim.fs.find({ "jest.config.ts", "jest.config.js" }, { upward = true, path = file, limit = 1 })
          return #config_file > 0 and vim.fn.fnamemodify(config_file[1], ":h") or vim.loop.cwd()
        end,
        -- To enable experimental test discovery for jest, uncomment the following line.
        -- This may improve performance in large repositories. If you do, you should also
        -- set `discovery.enabled = false` in the main neotest setup below.
        -- jest_test_discovery = true,
      }))
    end

    -- Playwright detection
    if exists_any({ "playwright.config.ts", "playwright.config.js" }) then
      -- NOTE: You can select the Playwright project to run with the `:NeotestPlaywrightProject` command.
      table.insert(adapters, require("neotest-playwright").adapter({
        options = {
          persist_project_selection = true,
          enable_dynamic_test_discovery = true,
          filter_dir = function(name)
            return name ~= "node_modules"
          end,
        },
      }))
    end

    -- Bun detection
    local has_bun_config = exists_any({ "bunfig.toml" })
    local has_bun_script = pj and pj.scripts and pj.scripts.test and pj.scripts.test == "bun test"
    if has_bun_config or has_bun_script then
      -- NOTE: The bun adapter does not currently support watch mode.
      table.insert(adapters, require("neotest-bun")())
    end

    require("neotest").setup({
      -- If you enable `jest_test_discovery`, you may want to disable neotest's discovery.
      -- discovery = { enabled = false },
      icons = {
        passed = "✔",
        failed = "✖",
        running = "⏳",
        skipped = "→",
      },
      output = {
        open_on_run = "short",
      },
      quickfix = {
        enabled = false,
      },
      adapters = adapters,
    })

    -- DAP setup for JS/TS
    -- NOTE: To use this, you need to install the vscode-js-debug adapter.
    -- One way to do this is to clone it and build it:
    -- git clone https://github.com/microsoft/vscode-js-debug.git ~/.local/share/nvim/dap/vscode-js-debug
    -- cd ~/.local/share/nvim/dap/vscode-js-debug && npm install && npm run compile
    -- The path can be configured in the setup below if it's not found automatically.
    require("dap-vscode-js").setup({
      adapters = { "pwa-node", "pwa-chrome", "pwa-msedge", "node-terminal" },
    })

    for _, lang in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact" }) do
      require("dap").configurations[lang] = {
        {
          type = "pwa-node",
          request = "launch",
          name = "Launch file",
          program = "${file}",
          cwd = "${workspaceFolder}",
        },
        {
          type = "pwa-node",
          request = "attach",
          name = "Attach",
          processId = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
        },
      }
    end
  end,
}
