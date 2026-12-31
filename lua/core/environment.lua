local sep = package.config:sub(1, 1) == "\\" and ";" or ":"

local mason_root = vim.env.MASON or (vim.fn.stdpath("data") .. "/mason")
vim.env.MASON = mason_root
local mason_bin = mason_root .. "/bin"

vim.env.PATH = mason_bin .. sep .. vim.env.PATH
