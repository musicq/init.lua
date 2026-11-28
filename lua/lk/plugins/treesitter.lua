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
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    opts = { select = { lookahead = true }, move = { set_jumps = true } },
    keys = function()
      local function sel(query)
        return function() require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects") end
      end
      local function move(fn, query)
        return function() require("nvim-treesitter-textobjects.move")[fn](query, "textobjects") end
      end
      local xo, nxo = { "x", "o" }, { "n", "x", "o" }
      return {
        { "af", sel("@function.outer"), mode = xo, desc = "a function" },
        { "if", sel("@function.inner"), mode = xo, desc = "inner function" },
        { "ac", sel("@class.outer"), mode = xo, desc = "a class" },
        { "ic", sel("@class.inner"), mode = xo, desc = "inner class" },
        { "aa", sel("@parameter.outer"), mode = xo, desc = "a parameter" },
        { "ia", sel("@parameter.inner"), mode = xo, desc = "inner parameter" },
        { "]f", move("goto_next_start", "@function.outer"), mode = nxo, desc = "Next function start" },
        { "[f", move("goto_previous_start", "@function.outer"), mode = nxo, desc = "Previous function start" },
        { "]F", move("goto_next_end", "@function.outer"), mode = nxo, desc = "Next function end" },
        { "[F", move("goto_previous_end", "@function.outer"), mode = nxo, desc = "Previous function end" },
      }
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
