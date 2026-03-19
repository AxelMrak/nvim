-- bootstrap lazy.nvim, LazyVim and your plugins

vim.env.PATH = "/usr/bin:/opt/homebrew/bin:" .. vim.env.PATH
require("config.lazy")
