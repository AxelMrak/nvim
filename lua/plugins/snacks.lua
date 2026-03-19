return {
  {
    "folke/snacks.nvim",
    opts = {
      bigfile = { enabled = true },
      explorer = { enabled = true, ignored = true, hidden = true },
      indent = { enabled = true },
      input = { enabled = true },
      picker = {
        enabled = true,
        sources = {
          explorer = {
            hidden = true,
            ignored = true,
          },
        },
      },
      notifier = { enabled = true },
      quickfile = { enabled = true },
      scope = { enabled = true },
      scroll = { enabled = true },
      statuscolumn = { enabled = true },
      words = { enabled = true },
      dashboard = {
        preset = {
          pick = function(cmd, opts)
            return LazyVim.pick(cmd, opts)()
          end,
          keys = {
            {
              icon = "󰉋 ",
              key = "d",
              desc = "Projects",
              action = function()
                vim.cmd("cd ~/Developer")
                require("snacks").picker.files()
              end,
            },
            { icon = "󰈞 ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = "󰊄 ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", title = "Recent Files", section = "recent_files", indent = 1, padding = { 1, 1 } },
            {
              icon = "󰒓 ",
              key = "c",
              desc = "Config",
              action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
            },
            { icon = "󰁯 ", key = "s", desc = "Restore Session", section = "session" },
            { icon = "󰏖 ", key = "x", desc = "Lazy Extras", action = ":LazyExtras" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = "󰩈 ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          {
            section = "terminal",
            cmd = [[echo '󰥔  '"$(date +'%H:%M')" && echo '󰃭  '"$(date +'%A, %d %B %Y')" && echo '' && echo '󰌢  '"$(hostname -s)" && echo '󰻠  '"$(uname -s) $(uname -m)" && echo '󰍛  '"$(sysctl -n hw.memsize | awk '{print int($1/1024/1024/1024)}')GB RAM" && echo '󰋊  '"$(df -h / | awk 'NR==2{print int($4)}')GB free" && echo '  Neovim '"$(nvim --version | head -1 | awk '{print $2}')"]],
            height = 8,
            padding = 1,
            align = "center",
          },
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
        },
      },
    },
  },
}
