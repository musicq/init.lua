local group = vim.api.nvim_create_augroup("lk_core", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Flash the yanked region
autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

-- Reopen files at the last cursor position
autocmd("BufReadPost", {
  group = group,
  callback = function(ev)
    local ft = vim.bo[ev.buf].filetype
    if ft == "gitcommit" or ft == "gitrebase" or vim.b[ev.buf].lk_last_loc then return end
    vim.b[ev.buf].lk_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Reload files changed outside Neovim
autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = group,
  callback = function()
    if vim.o.buftype ~= "nofile" then vim.cmd("checktime") end
  end,
})

-- Keep splits equal when the terminal is resized
autocmd("VimResized", {
  group = group,
  callback = function()
    local tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. tab)
  end,
})

-- Big / minified files get filetype "bigfile": no treesitter, LSP, indent
-- guides or folding, only cheap regex syntax for the real filetype.
local bigfile_size = 1.5 * 1024 * 1024
local bigfile_line_length = 1000 -- average chars per line (minified bundles)
vim.filetype.add({
  pattern = {
    [".*"] = {
      function(path, buf)
        if not path or not buf or vim.bo[buf].filetype == "bigfile" then return end
        if path ~= vim.fs.normalize(vim.api.nvim_buf_get_name(buf)) then return end
        local size = vim.fn.getfsize(path)
        if size <= 0 then return end
        if size > bigfile_size then return "bigfile" end
        local lines = vim.api.nvim_buf_line_count(buf)
        return (size - lines) / lines > bigfile_line_length and "bigfile" or nil
      end,
    },
  },
})
autocmd("FileType", {
  group = group,
  pattern = "bigfile",
  callback = function(ev)
    vim.notify("Big file: treesitter, LSP and indent guides disabled", vim.log.levels.INFO)
    vim.wo.foldmethod = "manual"
    vim.wo.conceallevel = 0
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      local ft = vim.filetype.match({ buf = ev.buf, filename = vim.api.nvim_buf_get_name(ev.buf) }) or ""
      vim.bo[ev.buf].syntax = ft ~= "bigfile" and ft or ""
    end)
  end,
})

-- Prose: wrap and spell-check
autocmd("FileType", {
  group = group,
  pattern = { "markdown", "gitcommit", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us"
    vim.opt_local.spelloptions = "camel,noplainbuffer"
  end,
})

-- Close helper windows with q
autocmd("FileType", {
  group = group,
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify", "startuptime", "fugitiveblame", "git" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, nowait = true })
  end,
})
