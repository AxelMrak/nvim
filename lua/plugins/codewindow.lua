return {
  {
    "gorbit99/codewindow.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      local ok, codewindow = pcall(require, "codewindow")
      if not ok then
        return
      end
      local has_ts = pcall(require, "nvim-treesitter.ts_utils")
      codewindow.setup({
        auto_enable = false,
        exclude_filetypes = { "NvimTree", "packer" },
        use_treesitter = has_ts,
        use_lsp = true,
        use_git = true,
        minimap_width = 15,
      })
      codewindow.apply_default_keybinds()
      vim.keymap.set("n", "<leader>m", codewindow.toggle_minimap, { desc = "Toggle Minimap" })
    end,
  },
}
