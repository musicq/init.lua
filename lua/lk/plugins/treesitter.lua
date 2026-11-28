local max_filesize = 1024 * 1024 -- skip treesitter on files over 1 MB

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local treesitter = require("nvim-treesitter")
      treesitter.setup()
      -- async; a no-op for parsers that are already installed
      treesitter.install({
        "lua",
        "vim",
        "vimdoc",
        "query",
        "javascript",
        "typescript",
        "tsx",
        "jsdoc",
        "rust",
        "go",
        "python",
        "html",
        "css",
        "scss",
        "json",
        "yaml",
        "toml",
        "bash",
        "c",
        "cpp",
        "markdown",
        "markdown_inline",
        "regex",
        "diff",
        "gitcommit",
        "git_rebase",
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("lk_treesitter", { clear = true }),
        callback = function(event)
          local buf = event.buf
          local ok_stat, stat = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
          if ok_stat and stat and stat.size > max_filesize then return end

          -- fails silently for filetypes without an installed parser
          if not pcall(vim.treesitter.start, buf) then return end

          local win = vim.fn.bufwinid(buf)
          if win ~= -1 then
            vim.wo[win][0].foldmethod = "expr"
            vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
          if event.match ~= "yaml" then vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      { "[c", function() require("treesitter-context").go_to_context() end, desc = "Go to treesitter context" },
    },
    opts = {
      multiwindow = false,
      max_lines = 0,
      line_numbers = true,
      multiline_threshold = 20,
      trim_scope = "outer",
      mode = "cursor",
    },
  },
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("ts_context_commentstring").setup({ enable_autocmd = false })
      -- native gc/gcc ask for commentstring through this hook (JSX-aware)
      local get_option = vim.filetype.get_option
      vim.filetype.get_option = function(filetype, option)
        return option == "commentstring" and require("ts_context_commentstring.internal").calculate_commentstring()
          or get_option(filetype, option)
      end
    end,
  },
}
