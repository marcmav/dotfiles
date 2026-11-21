-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-------------------------REMAP-------------------------
-------------------------------------------------------

-- redo with U instead of ctrl + r
vim.keymap.set("n", "U", "<C-r>")

-- toggle normal and terminal mode with "jj"
vim.keymap.set("i", "jj", "<Esc>", { noremap = true })
vim.keymap.set("t", "jj", "<C-\\><C-n>", { noremap = true, silent = true })

-- centralize when jumping accross the page
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- close buffer with ctlr + backspace
vim.keymap.set("n", "<C-Backspace>", "<leader>bd", { remap = true })

-------------------------------------------------------
-------------------------------------------------------

------------------------ADD-ONS------------------------
-------------------------------------------------------

-- open and close terminal with leader + t
vim.keymap.set("n", "<leader>t", function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buf].buftype == "terminal" then
            vim.api.nvim_buf_delete(buf, { force = true })
            return
        end
    end
    vim.cmd("split")
    vim.cmd("terminal")
    vim.api.nvim_win_set_height(0, 8)
end)

-------------------------------------------------------
-------------------------------------------------------
