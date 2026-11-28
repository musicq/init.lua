-- LSP setup on Neovim's native vim.lsp API. Server definitions come from
-- nvim-lspconfig's lsp/*.lua; binaries come from Mason's bin dir (on PATH via
-- options.lua), so mason.nvim itself never loads unless you run :Mason.
local M = {}

-- lspconfig names of servers to enable. oxfmt and tailwindcss only attach in
-- projects that have their config files; oxlint attaches to every JS/TS
-- project (see oxlint_root below). rust_analyzer is handled by rustaceanvim.
M.servers = {
  "lua_ls",
  "ts_ls", -- switch to "tsc" once a TypeScript 7 `tsc` is on PATH (never both)
  "oxlint", -- replaces eslint; convert eslint configs with `npx @oxlint/migrate`
  "oxfmt",
  "cssls",
  "css_variables",
  "tailwindcss",
  "gopls",
  "clangd",
  "bashls",
  "yamlls",
  "taplo",
}

-- Mason package names installed by :MasonInstallAll.
M.mason_packages = {
  "lua-language-server",
  "typescript-language-server",
  "oxlint",
  "oxfmt",
  "css-lsp",
  "css-variables-language-server",
  "tailwindcss-language-server",
  "gopls",
  "clangd",
  "bash-language-server",
  "yaml-language-server",
  "taplo",
  "rust-analyzer",
  "prettierd",
  "stylua",
}

M.virtual_text = { spacing = 2, source = "if_many", prefix = "●" }

-- Upstream oxlint only attaches where an oxlint config exists. Prefer that
-- directory, but fall back to the project root so oxlint (with its default
-- rules) lints every JS/TS project, as eslint did before.
function M.oxlint_root(bufnr, on_dir)
  if vim.api.nvim_buf_get_name(bufnr) == "" then return end
  if vim.fs.root(bufnr, { "deno.json", "deno.jsonc", "deno.lock" }) then return end
  local root = vim.fs.root(bufnr, { ".oxlintrc.json", ".oxlintrc.jsonc", "oxlint.config.ts" })
    or vim.fs.root(bufnr, {
      { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" },
      ".git",
    })
    or vim.fs.root(bufnr, "package.json")
  if root then on_dir(root) end
end

local function on_attach(event)
  local client = vim.lsp.get_client_by_id(event.data.client_id)
  if not client then return end
  local buf = event.buf

  local function map(mode, lhs, rhs, desc, extra)
    vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { buffer = buf, silent = true, desc = desc }, extra or {}))
  end

  map("n", "K", vim.lsp.buf.hover, "LSP hover")
  map("n", "gd", vim.lsp.buf.definition, "Go to definition")
  map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
  map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
  -- nowait: otherwise `gr` waits for Neovim's default grr/grn/gra/... maps
  map("n", "gr", vim.lsp.buf.references, "Go to references", { nowait = true })
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
  map("n", "gl", vim.diagnostic.open_float, "Line diagnostics")
  if client.name == "oxlint" then map("n", "<leader>cf", "<cmd>LspOxlintFixAll<cr>", "Oxlint fix all") end

  if client:supports_method("textDocument/documentHighlight", buf) and not vim.b[buf].lk_doc_highlight then
    vim.b[buf].lk_doc_highlight = true
    local group = vim.api.nvim_create_augroup("lk_lsp_highlight_" .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
      group = group,
      buffer = buf,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
      group = group,
      buffer = buf,
      callback = vim.lsp.buf.clear_references,
    })
    vim.api.nvim_create_autocmd("LspDetach", {
      group = group,
      buffer = buf,
      callback = function()
        vim.lsp.buf.clear_references()
        vim.b[buf].lk_doc_highlight = nil
        pcall(vim.api.nvim_del_augroup_by_id, group)
      end,
    })
  end
end

function M.setup()
  vim.diagnostic.config({
    severity_sort = true,
    update_in_insert = false,
    virtual_text = M.virtual_text,
    float = { source = "if_many" },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = " ",
        [vim.diagnostic.severity.WARN] = " ",
        [vim.diagnostic.severity.INFO] = " ",
        [vim.diagnostic.severity.HINT] = "󰌵 ",
      },
    },
  })

  vim.lsp.config("lua_ls", {
    settings = {
      Lua = {
        workspace = { checkThirdParty = false },
        completion = { callSnippet = "Replace" },
        hint = { enable = true, arrayIndex = "Disable" },
      },
    },
  })

  -- ts_ls only returns inlay hints when asked to (toggle with <leader>th)
  local ts_inlay = {
    includeInlayParameterNameHints = "literals",
    includeInlayFunctionParameterTypeHints = true,
    includeInlayVariableTypeHints = false,
    includeInlayPropertyDeclarationTypeHints = true,
    includeInlayFunctionLikeReturnTypeHints = true,
    includeInlayEnumMemberValueHints = true,
  }
  vim.lsp.config("ts_ls", {
    settings = { typescript = { inlayHints = ts_inlay }, javascript = { inlayHints = ts_inlay } },
  })

  vim.lsp.config("oxlint", { root_dir = M.oxlint_root })

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lk_lsp", { clear = true }),
    callback = on_attach,
  })

  vim.lsp.enable(M.servers)
end

function M.install_all()
  local registry = require("mason-registry")
  registry.refresh(function()
    local missing = vim.tbl_filter(function(name) return not registry.is_installed(name) end, M.mason_packages)
    if #missing == 0 then
      vim.notify("Mason: all packages already installed")
    else
      vim.cmd("MasonInstall " .. table.concat(missing, " "))
    end
  end)
end

return M
