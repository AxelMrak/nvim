return {
  {
    "tpope/vim-fugitive",
    cmd = { "Git", "G" },
    -- Keymaps centralized in which-key.lua
  },
  {
    "kdheepak/lazygit.nvim",
    cond = function()
      return vim.fn.executable("lazygit") == 1
    end,
    cmd = "LazyGit",
    -- Keymaps centralized in which-key.lua
  },
}

