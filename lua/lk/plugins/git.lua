return {
  {
    "lewis6991/gitsigns.nvim",
    -- After the first screen is drawn; setup attaches to buffers already open.
    event = "VeryLazy",
    keys = {
      { "<leader>bl", "<cmd>Gitsigns blame_line<cr>", desc = "Git blame line" },
      { "<leader>ph", "<cmd>Gitsigns preview_hunk<cr>", desc = "Git preview hunk" },
      { "<leader>pz", "<cmd>Gitsigns reset_hunk<cr>", desc = "Git reset hunk" },
    },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      attach_to_untracked = false,
      update_debounce = 100,
      max_file_length = 40000,
      preview_config = { style = "minimal", relative = "cursor", row = 0, col = 1 },
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc }) end
        map("n", "]h", function()
          if vim.wo.diff then return vim.cmd.normal({ "]c", bang = true }) end
          gs.nav_hunk("next")
        end, "Next git hunk")
        map("n", "[h", function()
          if vim.wo.diff then return vim.cmd.normal({ "[c", bang = true }) end
          gs.nav_hunk("prev")
        end, "Previous git hunk")
        map("n", "<leader>hs", gs.stage_hunk, "Stage/unstage hunk")
        map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
        map("v", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage selection")
        map("v", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset selection")
        map("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
        map("n", "<leader>hp", gs.preview_hunk_inline, "Preview hunk inline")
        map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line (full)")
        map("n", "<leader>hd", gs.diffthis, "Diff against index")
        map({ "o", "x" }, "ih", gs.select_hunk, "Select hunk")
      end,
    },
  },
  { "tpope/vim-fugitive", cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Gread", "Gwrite", "GBrowse" } },
}
