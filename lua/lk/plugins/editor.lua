-- oil's preview splits the window evenly; shrink the tree side to a fixed width
local OIL_TREE_WIDTH = 35
local function oil_preview_opened(tree_win)
  return function(err)
    if not err and vim.api.nvim_win_is_valid(tree_win) then vim.api.nvim_win_set_width(tree_win, OIL_TREE_WIDTH) end
  end
end

local function pick(name, opts)
  return function() require("telescope.builtin")[name](opts or {}) end
end

return {
  -- file explorer (replaces netrw; upstream advises against lazy-loading)
  {
    "stevearc/oil.nvim",
    lazy = false,
    keys = {
      -- preview opens on the left so the file tree stays on the right
      {
        "-",
        function()
          local win = vim.api.nvim_get_current_win()
          require("oil").open(nil, { preview = { split = "aboveleft" } }, oil_preview_opened(win))
        end,
        desc = "Open parent directory",
      },
    },
    opts = {
      default_file_explorer = true,
      delete_to_trash = true,
      columns = { "icon" },
      view_options = { show_hidden = true, natural_order = true },
      keymaps = {
        ["g?"] = "actions.show_help",
        ["l"] = "actions.select",
        ["<C-s>"] = "actions.select_vsplit",
        ["<C-h>"] = "actions.select_split",
        ["<C-t>"] = "actions.select_tab",
        ["<C-p>"] = {
          desc = "Toggle preview (tree stays narrow on the right)",
          callback = function()
            -- same toggle as actions.preview: close if already previewing this entry
            local preview, entry = require("oil.util").get_preview_win(), require("oil").get_cursor_entry()
            if preview and entry and vim.w[preview].oil_entry_id == entry.id then
              return vim.api.nvim_win_close(preview, true)
            end
            require("oil").open_preview({ split = "aboveleft" }, oil_preview_opened(vim.api.nvim_get_current_win()))
          end,
        },
        ["<C-c>"] = "actions.close",
        ["<C-l>"] = "actions.refresh",
        ["h"] = "actions.parent",
        ["_"] = "actions.open_cwd",
        ["`"] = "actions.cd",
        ["~"] = "actions.tcd",
        ["gs"] = "actions.change_sort",
        ["gx"] = "actions.open_external",
        ["g."] = "actions.toggle_hidden",
        ["g\\"] = "actions.toggle_trash",
      },
    },
  },

  -- fuzzy finder
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    keys = {
      { "<leader>pf", pick("find_files"), desc = "Find files" },
      { "<leader>pg", pick("live_grep"), desc = "Live grep" },
      { "<leader>pw", pick("grep_string"), desc = "Grep word / selection", mode = { "n", "x" } },
      { "<leader>o", pick("buffers", { sort_mru = true, ignore_current_buffer = true }), desc = "Buffers" },
      { "<leader>po", pick("oldfiles", { only_cwd = true }), desc = "Recent files (cwd)" },
      { "<leader>pr", pick("resume"), desc = "Resume last picker" },
      { "<leader>ps", pick("lsp_dynamic_workspace_symbols"), desc = "Workspace symbols" },
      { "<leader>pd", pick("diagnostics"), desc = "Diagnostics" },
      { "<leader>pe", pick("help_tags"), desc = "Help tags" },
      { "<leader>p/", pick("current_buffer_fuzzy_find"), desc = "Search in buffer" },
      { "<leader>pc", pick("commands"), desc = "Commands" },
    },
    config = function()
      local telescope = require("telescope")
      local actions = require("telescope.actions")
      telescope.setup({
        defaults = {
          selection_caret = "> ",
          path_display = { "smart" },
          file_ignore_patterns = { "^.git/", "node_modules/" },
          mappings = {
            i = {
              ["<C-n>"] = actions.cycle_history_next,
              ["<C-p>"] = actions.cycle_history_prev,
              ["<C-j>"] = actions.move_selection_next,
              ["<C-k>"] = actions.move_selection_previous,
              ["<C-c>"] = actions.close,
              ["<C-x>"] = actions.select_horizontal,
              ["<C-v>"] = actions.select_vertical,
              ["<C-t>"] = actions.select_tab,
              ["<C-u>"] = actions.preview_scrolling_up,
              ["<C-d>"] = actions.preview_scrolling_down,
              ["<Tab>"] = actions.toggle_selection + actions.move_selection_worse,
              ["<S-Tab>"] = actions.toggle_selection + actions.move_selection_better,
              ["<C-q>"] = actions.send_to_qflist + actions.open_qflist,
              ["<M-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
              ["<C-l>"] = actions.complete_tag,
              ["<C-_>"] = actions.which_key,
            },
            n = {
              ["<esc>"] = actions.close,
              ["<C-x>"] = actions.select_horizontal,
              ["<C-v>"] = actions.select_vertical,
              ["<C-t>"] = actions.select_tab,
              ["<Tab>"] = actions.toggle_selection + actions.move_selection_worse,
              ["<S-Tab>"] = actions.toggle_selection + actions.move_selection_better,
              ["<C-q>"] = actions.send_to_qflist + actions.open_qflist,
              ["<M-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
              ["H"] = actions.move_to_top,
              ["M"] = actions.move_to_middle,
              ["L"] = actions.move_to_bottom,
              ["gg"] = actions.move_to_top,
              ["G"] = actions.move_to_bottom,
              ["<C-u>"] = actions.preview_scrolling_up,
              ["<C-d>"] = actions.preview_scrolling_down,
              ["?"] = actions.which_key,
            },
          },
        },
        pickers = {
          find_files = { hidden = true },
          live_grep = { additional_args = { "--hidden" } },
        },
      })
      pcall(telescope.load_extension, "fzf")
    end,
  },

  -- motions: labelled f/F/t/T on the current line, <leader>j anywhere
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        char = { multi_line = false, jump_labels = true },
        search = { enabled = false },
      },
    },
    keys = {
      { "<leader>j", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash jump" },
      {
        "<leader>J",
        mode = { "n", "x", "o" },
        function() require("flash").treesitter() end,
        desc = "Flash treesitter select",
      },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote flash" },
    },
  },

  -- surround: ys{motion}{char}, ds{char}, cs{old}{new}, S in visual
  { "kylechui/nvim-surround", version = "^4", event = "VeryLazy", opts = {} },

  -- per-directory sessions (saved automatically on exit)
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      { "<leader>qs", function() require("persistence").load() end, desc = "Restore session (cwd)" },
      { "<leader>qS", function() require("persistence").select() end, desc = "Select session" },
      { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Restore last session" },
      { "<leader>qd", function() require("persistence").stop() end, desc = "Don't save this session" },
    },
  },

  -- harpoon 2
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = function()
      local function h() return require("harpoon") end
      return {
        { "<leader>a", function() h():list():add() end, desc = "Harpoon add file" },
        { "<C-q>", function() h().ui:toggle_quick_menu(h():list()) end, desc = "Harpoon menu" },
        { "<C-t>", function() h():list():select(1) end, desc = "Harpoon file 1" },
        { "<C-h>", function() h():list():select(2) end, desc = "Harpoon file 2" },
        { "<C-n>", function() h():list():select(3) end, desc = "Harpoon file 3" },
        { "<C-s>", function() h():list():select(4) end, desc = "Harpoon file 4" },
      }
    end,
    config = function() require("harpoon"):setup() end,
  },

  {
    "mbbill/undotree",
    cmd = "UndotreeToggle",
    keys = { { "<leader>u", "<cmd>UndotreeToggle<cr>", desc = "Undo tree" } },
  },

  -- terminal
  {
    "akinsho/toggleterm.nvim",
    keys = { { "<C-`>", desc = "Toggle terminal" } },
    cmd = "ToggleTerm",
    config = function()
      require("toggleterm").setup({
        size = 100,
        open_mapping = [[<C-`>]],
        hide_numbers = true,
        shade_terminals = true,
        shading_factor = 2,
        start_in_insert = true,
        insert_mappings = true,
        persist_size = true,
        direction = "vertical",
        close_on_exit = true,
        shell = vim.o.shell,
        float_opts = {
          border = "curved",
          winblend = 0,
          highlights = { border = "Normal", background = "Normal" },
        },
      })

      -- Maximize the current window, or restore the exact layout from before.
      -- The saved layout lives on the window, so each terminal toggles on its own.
      local function toggle_fullscreen()
        local saved = vim.w.term_fullscreen_restore
        if saved then
          vim.w.term_fullscreen_restore = nil
          vim.cmd(saved)
        else
          vim.w.term_fullscreen_restore = vim.fn.winrestcmd()
          vim.cmd("wincmd |")
          vim.cmd("wincmd _")
        end
      end

      vim.api.nvim_create_autocmd("TermOpen", {
        group = vim.api.nvim_create_augroup("lk_toggleterm", { clear = true }),
        pattern = "term://*",
        callback = function(ev)
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
          end
          map("t", [[<C-\>]], [[<C-\><C-n>]], "Exit terminal mode")
          -- Ctrl-M and Enter are the same key unless both are mapped (:h CTRL-I).
          -- Map <CR> to itself so Enter still reaches the shell; Ghostty sends
          -- Ctrl-M distinctly (CSI u), so Ctrl-M is free to toggle fullscreen.
          map({ "t", "n" }, "<CR>", "<CR>", "Enter")
          map({ "t", "n" }, "<C-m>", toggle_fullscreen, "Toggle terminal fullscreen")
          map({ "t", "n" }, "<M-m>", toggle_fullscreen, "Toggle terminal fullscreen")
        end,
      })
    end,
  },

  -- symbols outline
  {
    "stevearc/aerial.nvim",
    cmd = { "AerialToggle", "AerialNavToggle" },
    keys = {
      { "gs", "<cmd>AerialNavToggle<cr>", desc = "Aerial nav toggle" },
    },
    opts = {
      backends = { "treesitter", "lsp", "markdown", "asciidoc", "man" },
      layout = {
        max_width = { 40, 0.2 },
        min_width = 10,
        default_direction = "float",
        placement = "window",
        resize_to_content = true,
        preserve_equality = false,
      },
      attach_mode = "window",
      close_automatic_events = {},
      keymaps = {
        ["?"] = "actions.show_help",
        ["g?"] = "actions.show_help",
        ["<CR>"] = "actions.jump",
        ["<2-LeftMouse>"] = "actions.jump",
        ["<C-v>"] = "actions.jump_vsplit",
        ["<C-s>"] = "actions.jump_split",
        ["p"] = "actions.scroll",
        ["<C-j>"] = "actions.down_and_scroll",
        ["<C-k>"] = "actions.up_and_scroll",
        ["{"] = "actions.prev",
        ["}"] = "actions.next",
        ["[["] = "actions.prev_up",
        ["]]"] = "actions.next_up",
        ["q"] = "actions.close",
        ["o"] = "actions.tree_toggle",
        ["za"] = "actions.tree_toggle",
        ["O"] = "actions.tree_toggle_recursive",
        ["zA"] = "actions.tree_toggle_recursive",
        ["l"] = "actions.tree_open",
        ["zo"] = "actions.tree_open",
        ["L"] = "actions.tree_open_recursive",
        ["zO"] = "actions.tree_open_recursive",
        ["h"] = "actions.tree_close",
        ["zc"] = "actions.tree_close",
        ["H"] = "actions.tree_close_recursive",
        ["zC"] = "actions.tree_close_recursive",
        ["zr"] = "actions.tree_increase_fold_level",
        ["zR"] = "actions.tree_open_all",
        ["zm"] = "actions.tree_decrease_fold_level",
        ["zM"] = "actions.tree_close_all",
        ["zx"] = "actions.tree_sync_folds",
        ["zX"] = "actions.tree_sync_folds",
      },
      lazy_load = true,
      disable_max_lines = 10000,
      disable_max_size = 2000000,
      filter_kind = { "Class", "Constructor", "Enum", "Function", "Interface", "Module", "Method", "Struct" },
      highlight_mode = "split_width",
      highlight_closest = true,
      highlight_on_hover = true,
      highlight_on_jump = 300,
      autojump = true,
      ignore = {
        unlisted_buffers = false,
        diff_windows = true,
        filetypes = {},
        buftypes = "special",
        wintypes = "special",
      },
      manage_folds = false,
      link_folds_to_tree = false,
      link_tree_to_folds = true,
      nerd_font = "auto",
      open_automatic = false,
      post_jump_cmd = "normal! zz",
      close_on_select = false,
      update_events = "TextChanged,InsertLeave",
      show_guides = false,
      float = { relative = "win", max_height = 0.9, min_height = { 8, 0.1 } },
      nav = {
        max_height = 0.9,
        min_height = { 10, 0.1 },
        max_width = 0.8,
        min_width = { 0.2, 20 },
        win_opts = { cursorline = true, winblend = 10 },
        autojump = true,
        preview = true,
        keymaps = {
          ["<CR>"] = "actions.jump",
          ["<2-LeftMouse>"] = "actions.jump",
          ["<C-v>"] = "actions.jump_vsplit",
          ["<C-s>"] = "actions.jump_split",
          ["h"] = "actions.left",
          ["l"] = "actions.right",
          ["<C-c>"] = "actions.close",
        },
      },
      lsp = { diagnostics_trigger_update = false, update_when_errors = true, update_delay = 300 },
      treesitter = { update_delay = 300 },
      markdown = { update_delay = 300 },
    },
  },
}
