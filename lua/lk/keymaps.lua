local map = vim.keymap.set

vim.g.mapleader = " "
vim.g.maplocalleader = " "
map("", "<Space>", "<Nop>")

-- Clear search highlight on <Esc> / <C-[>
local function cancel_hlsearch()
  if vim.v.hlsearch == 1 then
    vim.cmd("nohlsearch")
  else
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
  end
end
map("n", "<Esc>", cancel_hlsearch, { silent = true })
map("n", "<C-[>", cancel_hlsearch, { silent = true })
map("n", "<leader>nl", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Clipboard / yank
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "Y", "Vy")
-- Paste over a selection without overwriting the register (built-in visual P)
map("x", "p", "P")

-- Insert-mode cursor movement
map("i", "<C-b>", "<Left>")
map("i", "<C-f>", "<Right>")

-- Config
map("n", "<leader>sc", "<cmd>e $MYVIMRC<cr>", { desc = "Edit config" })
map("n", "<leader>sv", "<cmd>source %<cr>", { desc = "Source current file" })

-- Windows
map("n", "<M-h>", "<C-w>h", { desc = "Window left" })
map("n", "<M-l>", "<C-w>l", { desc = "Window right" })
map("n", "<M-k>", "<C-w>k", { desc = "Window up" })
map("n", "<M-j>", "<C-w>j", { desc = "Window down" })
map("n", "<A-Up>", "<cmd>resize +2<cr>")
map("n", "<A-Down>", "<cmd>resize -2<cr>")
map("n", "<A-Left>", "<cmd>vertical resize -2<cr>")
map("n", "<A-Right>", "<cmd>vertical resize +2<cr>")

-- Visual: keep selection when indenting; move lines
map("v", "<", "<gv")
map("v", ">", ">gv")
map("x", "<A-j>", ":move '>+1<cr>gv=gv", { silent = true, desc = "Move selection down" })
map("x", "<A-k>", ":move '<-2<cr>gv=gv", { silent = true, desc = "Move selection up" })

-- Terminal window navigation: same Alt-h/j/k/l as normal mode so Ctrl-h/j/k/l
-- go back to the shell (backspace, accept-line, kill-line, clear-screen).
map("t", "<M-h>", [[<C-\><C-n><C-w>h]], { desc = "Window left" })
map("t", "<M-j>", [[<C-\><C-n><C-w>j]], { desc = "Window down" })
map("t", "<M-k>", [[<C-\><C-n><C-w>k]], { desc = "Window up" })
map("t", "<M-l>", [[<C-\><C-n><C-w>l]], { desc = "Window right" })

-- Diagnostics / toggles
map("n", "<leader>xq", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })
map(
  "n",
  "<leader>th",
  function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 }) end,
  { desc = "Toggle inlay hints" }
)
map("n", "<leader>tv", function()
  local cfg = vim.diagnostic.config() or {}
  if cfg.virtual_lines then
    vim.diagnostic.config({ virtual_lines = false, virtual_text = require("lk.lsp").virtual_text })
  else
    vim.diagnostic.config({ virtual_lines = { current_line = true }, virtual_text = false })
  end
end, { desc = "Toggle diagnostic virtual lines" })

-- Plugin keymaps live with their plugin specs (lua/lk/plugins/*)
