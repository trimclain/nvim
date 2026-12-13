local opts = { noremap = true, silent = true, buf = 0 }
local keymap = vim.keymap.set

vim.opt_local.colorcolumn = "100"
vim.opt_local.textwidth = 100

-- set a break point for undo after Space
keymap("i", "<space>", "<space><c-g>u", opts)

-- change the spellcheck language
keymap("n", "<leader>md", "<cmd>setlocal spelllang=de<cr>", opts)
keymap("n", "<leader>me", "<cmd>setlocal spelllang=en<cr>", opts)

keymap("i", "--", "—", opts)
