-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- Move vertically faster
map({ "n", "x" }, "J", "5j", { desc = "Move Down 5 Lines" })
map({ "n", "x" }, "K", "5k", { desc = "Move Up 5 Lines" })

-- Native J (join lines) is shadowed by J -> 5j above; expose it here.
-- Non-recursive, so counts (3<leader>J), visual selections and dot-repeat work.
map({ "n", "x" }, "<leader>J", "J", { desc = "Join Lines" })

-- Neovim core sets a buffer-local K -> hover mapping on LSP attach (before this
-- file's global K mapping even exists), and buffer-local always wins over global.
-- Reassert K as buffer-local here so it beats that default in LSP buffers too.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_keymaps_lsp_attach", { clear = true }),
  callback = function(event)
    map({ "n", "x" }, "K", "5k", { buffer = event.buf, desc = "Move Up 5 Lines" })
  end,
})

map("n", "<leader>W", "<cmd>wa<cr>", { desc = "Save All" })

-- System clipboard
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to Clipboard" })
map("x", "<leader>d", '"+d', { desc = "Delete to Clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from Clipboard" })
map({ "n", "x" }, "<leader>P", '"+P', { desc = "Paste from Clipboard (before)" })

map("n", "<leader>fy", function()
  local relpath = vim.fs.relpath(LazyVim.root.get(), vim.api.nvim_buf_get_name(0)) or vim.fn.expand("%:.")
  vim.fn.setreg("+", relpath)
  vim.notify("Yanked root-relative path: " .. relpath)
end, { desc = "Yank Buffer Path from Root Dir" })

vim.keymap.set("n", "<leader>be", function()
  local explorer = Snacks.explorer.reveal()
  if explorer then
    explorer:focus()
  end
end, { desc = "Reveal current buffer in Snacks Explorer" })

-- Reselect last pasted text
map("n", "gp", function()
  return "`[" .. vim.fn.getregtype():sub(1, 1) .. "`]"
end, { expr = true, desc = "Select Last Pasted Text" })

-- Typo-tolerant commands
for typo, cmd in pairs({ W = "write", Wa = "wall", Wq = "wq", Wqa = "wqall", Q = "quit" }) do
  vim.api.nvim_create_user_command(typo, function(opts)
    vim.cmd(cmd .. (opts.bang and "!" or "") .. " " .. opts.args)
  end, { bang = true, nargs = "*", complete = "file", desc = ":" .. cmd })
end
