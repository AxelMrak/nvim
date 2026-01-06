return {
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        mode = "buffers",
        numbers = "none",
        diagnostics = "nvim_lsp",
        show_close_icon = false,
        show_buffer_close_icons = false,
        always_show_bufferline = false,
        color_icons = true,
        separator_style = "thin",
        indicator = { style = "underline" },
        offsets = {
          { filetype = "NvimTree", text = "Files", text_align = "left", separator = true },
        },
      },
    },
    keys = {
      -- Non-leader keys stay here (Shift+H/L for buffer navigation)
      { "<S-l>", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
      { "<S-h>", "<cmd>BufferLineCyclePrev<CR>", desc = "Prev buffer" },
      -- Leader keys centralized in which-key.lua
    },
  },
}
