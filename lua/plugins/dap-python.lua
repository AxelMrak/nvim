-- lua/plugins/dap-python.lua
-- Python debugging with debugpy
return {
  "mfussenegger/nvim-dap-python",
  dependencies = { "mfussenegger/nvim-dap" },
  ft = "python",
  config = function()
    local dap_python = require("dap-python")
    local debugpy_path = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
    dap_python.setup(debugpy_path)
    dap_python.test_runner = "pytest"
  end,
  -- Keymaps set via autocmd in which-key.lua for buffer-local bindings
}
