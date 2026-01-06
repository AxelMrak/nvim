-- lua/plugins/package-info.lua
-- Show package versions in package.json
return {
  "vuki656/package-info.nvim",
  dependencies = { "MunifTanjim/nui.nvim" },
  event = "BufRead package.json",
  opts = {
    colors = {
      up_to_date = "#3C4048",
      outdated = "#d19a66",
    },
    icons = {
      enable = true,
      style = {
        up_to_date = "|  ",
        outdated = "|  ",
      },
    },
    autostart = true,
    hide_up_to_date = false,
    hide_unstable_versions = true,
  },
  -- Keymaps set via autocmd in which-key.lua for buffer-local bindings
}
