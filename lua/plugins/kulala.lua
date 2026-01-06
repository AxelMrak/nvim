-- lua/plugins/kulala.lua
-- REST client for testing APIs (FastAPI, Express, etc.)
return {
  "mistweaverco/kulala.nvim",
  ft = "http",
  -- Keymaps set via autocmd in which-key.lua for buffer-local bindings
  opts = {
    default_view = "body",
    dev = { enable = false },
    debug = false,
  },
}
