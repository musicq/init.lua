return {
  { "nvim-tree/nvim-web-devicons" },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    config = function()
      local hide_in_width = function() return vim.fn.winwidth(0) > 80 end
      require("lualine").setup({
        options = {
          icons_enabled = true,
          theme = "auto",
          globalstatus = true,
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
          disabled_filetypes = { "dashboard", "oil", "Outline" },
          always_divide_middle = true,
        },
        sections = {
          lualine_a = {
            { "branch", icon = "" },
            {
              "diagnostics",
              sources = { "nvim_diagnostic" },
              sections = { "error", "warn" },
              symbols = { error = " ", warn = " " },
              colored = false,
              update_in_insert = false,
              always_visible = true,
            },
          },
          lualine_b = { { "mode", fmt = function(str) return "-- " .. str .. " --" end } },
          lualine_c = { function() return vim.fn.expand("%:p") end },
          lualine_x = {
            {
              "diff",
              colored = false,
              symbols = { added = " ", modified = " ", removed = " " },
              cond = hide_in_width,
            },
            function() return "spaces: " .. vim.bo.shiftwidth end,
            "encoding",
            { "filetype", icons_enabled = false },
          },
          lualine_y = { { "location", padding = 0 } },
          lualine_z = {
            function()
              local chars = { "__", "▁▁", "▂▂", "▃▃", "▄▄", "▅▅", "▆▆", "▇▇", "██" }
              local ratio = vim.fn.line(".") / vim.fn.line("$")
              return chars[math.max(1, math.ceil(ratio * #chars))]
            end,
          },
        },
      })
    end,
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local hooks = require("ibl.hooks")
      hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
        vim.api.nvim_set_hl(0, "IndentLineColor", { fg = "#262626" })
        vim.api.nvim_set_hl(0, "ActiveIndentLineColor", { fg = "#5C5C5C" })
      end)
      require("ibl").setup({
        indent = { highlight = { "IndentLineColor" }, char = "▏" },
        scope = { highlight = { "ActiveIndentLineColor" } },
        exclude = { filetypes = { "oil", "help", "lazy", "mason", "toggleterm", "bigfile" } },
      })
      hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
    end,
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    cmd = "RenderMarkdown",
    opts = { enabled = false },
    keys = {
      { "<leader>mp", "<cmd>RenderMarkdown buf_toggle<cr>", desc = "Toggle Markdown preview" },
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      spec = {
        { "<leader>p", group = "pick / peek" },
        { "<leader>h", group = "git hunk" },
        { "<leader>t", group = "toggle" },
        { "<leader>x", group = "diagnostics" },
        { "<leader>s", group = "config" },
        { "<leader>m", group = "markdown" },
        { "<leader>r", group = "rename" },
        { "<leader>c", group = "code" },
        { "<leader>b", group = "blame" },
        { "<leader>q", group = "session" },
      },
    },
    keys = {
      { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer keymaps" },
    },
  },
}
