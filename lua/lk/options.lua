local opt = vim.opt

-- UI
opt.guicursor = ""
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.laststatus = 3 -- one global statusline
opt.showmode = false -- lualine shows the mode
opt.winborder = "rounded" -- default border for every floating window
opt.pumheight = 12
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.wrap = false
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"
opt.fillchars = { eob = " " }
opt.shortmess:append({ I = true, c = true })

-- Editing
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.virtualedit = "block"
opt.confirm = true -- ask instead of failing on :q with unsaved changes
opt.completeopt = "menu,menuone,noselect,popup"
opt.isfname:append("@-@")

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split" -- live preview of :s

-- Files
opt.swapfile = false
opt.backup = false
opt.undofile = true
opt.undodir = os.getenv("HOME") .. "/.vim/undodir"

-- Timing
opt.updatetime = 200
opt.timeoutlen = 400

-- Folding: treesitter sets foldexpr per window (see plugins/treesitter.lua);
-- everything starts open.
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldtext = ""

-- Disable unused providers
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- Put Mason-installed binaries on PATH without loading mason.nvim at startup.
vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH
