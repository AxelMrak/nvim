return {
  {
    "3rd/image.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      require("image").setup({
        backend = "kitty", -- Ghostty supports Kitty Graphics Protocol
        processor = "magick_cli", -- default, no LuaRocks needed

        integrations = {
          markdown = {
            enabled = true,
            clear_in_insert_mode = false,
            download_remote_images = true,
            only_render_image_at_cursor = false,
            only_render_image_at_cursor_mode = "popup",
            filetypes = { "markdown", "vimwiki" },
          },
        },

        max_height_window_percentage = 50,
        scale_factor = 1.0,
        hijack_file_patterns = {
          "*.png",
          "*.jpg",
          "*.jpeg",
          "*.gif",
          "*.webp",
          "*.avif",
        },
      })
    end,
  },
}
