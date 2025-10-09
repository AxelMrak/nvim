return {
  {
    "folke/sidekick.nvim",
    event = "VeryLazy",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "folke/snacks.nvim",
      "zbirenbaum/copilot.lua",
    },
    opts = {
      cli = {
        mux = {
          enabled = false,
        },
      },
    },
    keys = {
      {
        "<Tab>",
        function()
          local ok, sidekick = pcall(require, "sidekick")
          if not ok then return "<Tab>" end
          if sidekick.nes_jump_or_apply and sidekick.nes_jump_or_apply() then
            return "<Ignore>"
          end
          return "<Tab>"
        end,
        mode = "n",
        expr = true,
        silent = true,
        desc = "Sidekick Next Edit",
      },
      {
        "<C-.>",
        function()
          require("sidekick.cli").focus()
        end,
        mode = { "n", "x", "i", "t" },
        desc = "Sidekick Focus CLI",
      },
      {
        "<leader>aa",
        function()
          require("sidekick.cli").toggle({ focus = true })
        end,
        mode = { "n", "v" },
        desc = "Sidekick Toggle CLI",
      },
      {
        "<leader>ac",
        function()
          require("sidekick.cli").toggle({ name = "claude", focus = true })
        end,
        mode = { "n", "v" },
        desc = "Sidekick Claude",
      },
      {
        "<leader>ag",
        function()
          require("sidekick.cli").toggle({ name = "grok", focus = true })
        end,
        mode = { "n", "v" },
        desc = "Sidekick Grok",
      },
      {
        "<leader>ap",
        function()
          require("sidekick.cli").select_prompt()
        end,
        mode = { "n", "v" },
        desc = "Sidekick Prompt Picker",
      },
    },
    config = function(_, opts)
      require("sidekick").setup(opts)
    end,
  },
}
