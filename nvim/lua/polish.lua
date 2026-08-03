-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here

-- soft-wrap long lines at word boundaries, with a visible continuation marker
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.showbreak = "» "

vim.opt.clipboard = "unnamedplus" -- yank to the system clipboard
vim.opt.swapfile = false
vim.opt.tabstop = 2
vim.opt.winborder = "rounded"
