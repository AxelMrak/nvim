-- lua/plugins/gitlinker.lua
-- Generate GitHub/GitLab links to current line
return {
  "ruifm/gitlinker.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
    mappings = nil, -- Keymaps centralized in which-key.lua
  },
}
