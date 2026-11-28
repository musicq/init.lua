return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function() require("lk.lsp").setup() end,
  },
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUpdate", "MasonLog", "MasonInstallAll" },
    config = function()
      require("mason").setup({ PATH = "skip" }) -- options.lua already prepends mason/bin
      vim.api.nvim_create_user_command(
        "MasonInstallAll",
        function() require("lk.lsp").install_all() end,
        { desc = "Install every LSP/formatter this config expects" }
      )
    end,
  },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
    },
  },
  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    ft = "rust",
  },
  {
    "nvimdev/lspsaga.nvim",
    cmd = "Lspsaga",
    keys = {
      { "g.", "<cmd>Lspsaga code_action<cr>", desc = "Code action" },
      { "<leader>pk", "<cmd>Lspsaga peek_definition<cr>", desc = "Peek definition" },
      { "<leader>fi", "<cmd>Lspsaga finder<cr>", desc = "LSP finder" },
    },
    opts = {
      ui = { code_action = "" },
      lightbulb = { enable = false },
      symbol_in_winbar = { enable = false },
    },
  },
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = { "Format", "ConformInfo" },
    keys = {
      {
        "<M-S-f>",
        function() require("conform").format({ lsp_format = "fallback", timeout_ms = 1000 }) end,
        mode = { "n", "v" },
        desc = "Format file or range",
      },
    },
    config = function()
      local conform = require("conform")
      local prettier = { "prettierd", "prettier", stop_after_first = true }
      conform.setup({
        formatters_by_ft = {
          javascript = prettier,
          typescript = prettier,
          javascriptreact = prettier,
          typescriptreact = prettier,
          svelte = prettier,
          css = prettier,
          scss = prettier,
          html = prettier,
          json = prettier,
          jsonc = prettier,
          yaml = prettier,
          markdown = prettier,
          graphql = prettier,
          lua = { "stylua" },
          python = { "isort", "black" },
        },
        formatters = {
          -- only where the project has a stylua.toml; otherwise lua_ls formats
          stylua = { require_cwd = true },
        },
        format_on_save = { lsp_format = "fallback", timeout_ms = 1000 },
      })

      vim.api.nvim_create_user_command("Format", function(args)
        local range = nil
        if args.range ~= 0 then range = { start = { args.line1, 0 }, ["end"] = { args.line2, 0 } } end
        conform.format({ lsp_format = "fallback", timeout_ms = 1000, range = range })
      end, { range = true })
    end,
  },
}
