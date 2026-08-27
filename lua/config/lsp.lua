local M = {}
local U = require("util")

---@param count integer
---@param severity string | nil
function M.diagnostic_jump(count, severity)
  local opts = {
    count = count,
    severity = severity and vim.diagnostic.severity[severity] or nil,
  }
  return function()
    vim.diagnostic.jump(opts)
  end
end

function M.toggle_virtual_lines_diagnostic()
  local current_config = vim.diagnostic.config()
  local virtual_lines = current_config.virtual_lines ---@diagnostic disable-line: need-check-nil
  local status, new_config

  if not virtual_lines then
    status = "enabled"
    new_config = { virtual_lines = true }
  elseif type(virtual_lines) == "boolean" and virtual_lines then
    status = "enabled current line"
    new_config = { virtual_lines = { current_line = true } }
  else
    status = "disabled"
    new_config = { virtual_lines = false }
  end

  vim.diagnostic.config(new_config)
  vim.notify("Diagnostics virtual lines " .. status)
end

vim.api.nvim_create_user_command("LspToggleVirtualLinesDiagnostic", function()
  M.toggle_virtual_lines_diagnostic()
end, { desc = "Toggle virtual lines diagnostics" })

function M.restart_lsp(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr })

  for _, client in ipairs(clients) do
    vim.lsp.stop_client(client.id)
  end

  vim.defer_fn(function()
    vim.cmd("edit")
  end, 100)
end

vim.api.nvim_create_user_command("LspRestart", function()
  M.restart_lsp()
end, { desc = "Restart LSP for the current buffer" })

---@param client vim.lsp.Client
---@param msg string[]
local function format_client(client, msg)
  msg[#msg + 1] = string.format("  %s (ID: %d)", client.name, client.id)
  msg[#msg + 1] = "    Root: " .. (client.config.root_dir or "N/A")
  msg[#msg + 1] = "    Filetypes: "
    .. table.concat(client.config.filetypes or {}, ", ")

  local caps = client.server_capabilities
  if not caps then
    msg[#msg + 1] = "    No capabilities reported"
    msg[#msg + 1] = ""
    return
  end

  local features = {}

  if caps.completionProvider then
    table.insert(features, "completion")
  end
  if caps.hoverProvider then
    table.insert(features, "hover")
  end
  if caps.definitionProvider then
    table.insert(features, "definition")
  end
  if caps.referencesProvider then
    table.insert(features, "references")
  end
  if caps.renameProvider then
    table.insert(features, "rename")
  end
  if caps.codeActionProvider then
    table.insert(features, "code_action")
  end
  if caps.documentFormattingProvider then
    table.insert(features, "formatting")
  end

  msg[#msg + 1] = "    Features: " .. table.concat(features, ", ")
  msg[#msg + 1] = ""
end

function M.lsp_status()
  local bufnr = vim.api.nvim_get_current_buf()
  local buf_clients = vim.lsp.get_clients({ bufnr = bufnr })
  local all_clients = vim.lsp.get_clients()
  local msg = {}

  -- Find clients not attached to the current buffer
  local buf_client_ids = {}
  for _, client in ipairs(buf_clients) do
    buf_client_ids[client.id] = true
  end

  local other_clients = {}
  for _, client in ipairs(all_clients) do
    if not buf_client_ids[client.id] then
      table.insert(other_clients, client)
    end
  end

  if #buf_clients == 0 and #other_clients == 0 then
    vim.notify("No LSP clients running", vim.log.levels.WARN)
    return
  end

  if #buf_clients > 0 then
    msg[#msg + 1] = "Buffer " .. bufnr .. " (" .. #buf_clients .. "):"
    msg[#msg + 1] =
      "─────────────────────────────────"

    for _, client in ipairs(buf_clients) do
      format_client(client, msg)
    end
  end

  if #other_clients > 0 then
    msg[#msg + 1] = "Other (" .. #other_clients .. "):"
    msg[#msg + 1] =
      "─────────────────────────────────"
    for _, client in ipairs(other_clients) do
      format_client(client, msg)
    end
  end

  Snacks.win({
    text = msg,
    width = 0.6,
    height = function(win)
      local max_height = vim.api.nvim_win_get_height(0) * 0.6
      return math.floor(U.height_for_content(msg, 1), max_height)
    end,
    wo = {
      wrap = true,
      signcolumn = "no",
    },
  })
end

vim.api.nvim_create_user_command(
  "LspStatus",
  M.lsp_status,
  { desc = "Show detailed LSP status" }
)

function M.check_lsp_capabilities()
  local bufnr = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  local msg = {}

  if #clients == 0 then
    vim.notify("No LSP clients attached", vim.log.levels.WARN)
    return
  end

  for _, client in ipairs(clients) do
    msg[#msg + 1] = "LSP Client: " .. client.name
    local caps = client.server_capabilities
    if not caps then
      msg[#msg + 1] = "  No capabilities reported"
      msg[#msg + 1] = ""
      goto continue_caps
    end

    local capability_list = {
      { "Completion", caps.completionProvider },
      { "Hover", caps.hoverProvider },
      { "Signature Help", caps.signatureHelpProvider },
      { "Go to Definition", caps.definitionProvider },
      { "Go to Declaration", caps.declarationProvider },
      { "Go to Implementation", caps.implementationProvider },
      { "Go to Type Definition", caps.typeDefinitionProvider },
      { "Find References", caps.referencesProvider },
      { "Document Highlight", caps.documentHighlightProvider },
      { "Document Symbol", caps.documentSymbolProvider },
      { "Workspace Symbol", caps.workspaceSymbolProvider },
      { "Code Action", caps.codeActionProvider },
      { "Code Lens", caps.codeLensProvider },
      { "Document Formatting", caps.documentFormattingProvider },
      { "Document Range Formatting", caps.documentRangeFormattingProvider },
      { "Rename", caps.renameProvider },
      { "Folding Range", caps.foldingRangeProvider },
      { "Selection Range", caps.selectionRangeProvider },
    }

    for _, cap in ipairs(capability_list) do
      local status = cap[2] and "✓" or "✗"
      msg[#msg + 1] = string.format("  %s %s", status, cap[1])
    end
    msg[#msg + 1] = ""
    ::continue_caps::
  end

  vim.notify(table.concat(msg, "\n"), vim.log.levels.INFO)
end

vim.api.nvim_create_user_command(
  "LspCapabilities",
  M.check_lsp_capabilities,
  { desc = "Show LSP capabilities" }
)

local keys = {
  {
    "n",
    "gl",
    vim.diagnostic.open_float,
    { desc = "line diagnostics" },
  },
  {
    "n",
    "K",
    vim.lsp.buf.hover,
    { desc = "Lsp Hover" },
  },
  {
    "n",
    "gK",
    vim.lsp.buf.signature_help,
    { desc = "LSP Signature help" },
  },
  {
    "n",
    "<leader>cl",
    vim.lsp.codelens.run,
    { desc = "CodeLens action" },
  },
  {
    "n",
    "<leader>cq",
    vim.diagnostic.setloclist,
    { desc = "Quickfix" },
  },
  {
    "n",
    "<leader>cr",
    vim.lsp.buf.rename,
    { desc = "Global rename" },
  },
  {
    "n",
    "<leader>lr",
    M.restart_lsp,
    { desc = "Restart" },
  },
  { "n", "<leader>lS", M.lsp_status, { desc = "Status" } },
  {
    "n",
    "<leader>lT",
    M.toggle_virtual_lines_diagnostic,
    { desc = "Toggle line diagnostics" },
  },
  {
    "i",
    "<c-k>",
    vim.lsp.buf.signature_help,
    { desc = "Signature help" },
  },
  {
    "n",
    "]e",
    M.diagnostic_jump(1, "ERROR"),
    { desc = "Next error" },
  },
  {
    "n",
    "[e",
    M.diagnostic_jump(-1, "ERROR"),
    { desc = "Prev error" },
  },
  {
    "n",
    "]i",
    M.diagnostic_jump(1, "INFO"),
    { desc = "Next info" },
  },
  {
    "n",
    "[i",
    M.diagnostic_jump(-1, "INFO"),
    { desc = "Prev info" },
  },
  {
    "n",
    "]t",
    M.diagnostic_jump(1, "HINT"),
    { desc = "Next hint" },
  },
  {
    "n",
    "[t",
    M.diagnostic_jump(-1, "HINT"),
    { desc = "Prev hint" },
  },
  {
    "n",
    "]w",
    M.diagnostic_jump(1, "WARN"),
    { desc = "Next warning" },
  },
  {
    "n",
    "[w",
    M.diagnostic_jump(-1, "WARN"),
    { desc = "Prev warning" },
  },
}

---@param buffer integer
function M.on_attach(buffer)
  local keymap = require("util").keymap
  for _, key in pairs(keys) do
    key[4].buffer = buffer
    keymap(key[1], key[2], key[3], key[4])
  end
end

-- This is where you enable features that only work
-- if there is a language server active in the file
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP on-attach",
  callback = function(event)
    M.on_attach(event.buf)
  end,
})

-- This is copied straight from blink
-- https://cmp.saghen.dev/installation#merging-lsp-capabilities
local capabilities = {
  textDocument = {
    foldingRange = {
      dynamicRegistration = false,
      lineFoldingOnly = true,
    },
  },
}

capabilities = require("blink.cmp").get_lsp_capabilities(capabilities)

-- Setup language servers.
vim.lsp.config("*", {
  capabilities = capabilities,
  root_markers = { ".git" },
})

-- Enable each language server by filename under the lsp/ folder
vim.lsp.enable({
  -- github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#buf_ls
  "buf_ls",
  -- github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#ccls
  -- "ccls",
  -- github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#dockerls
  "dockerls",
  -- github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#golangci_lint_ls
  "golangci_lint_ls",
  -- github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#gopls
  "gopls",
  -- github.com/graphql/graphiql/tree/main/packages/graphql-language-service-cli
  "graphql",
  -- github.com/hrsh7th/vscode-langservers-extracted
  "jsonls",
  -- github.com/sumneko/lua-language-server
  "lua_ls",
  -- microsoft.github.io/pyright/#/
  -- "pyright",
  -- github.com/stoplightio/spectral
  -- "spectral",
  -- github.com/hyperledger/solang
  -- "solang",
  -- github.com/ethereum/solc-js
  -- "solc",
  -- github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#solidity_ls_nomicfoundation
  "solidity_ls_nomicfoundation",
  -- github.com/joe-re/sql-language-server
  "sqlls",
  -- github.com/hashicorp/terraform-ls
  "terraformls",
  -- github.com/typescript-language-server/typescript-language-server
  "ts_ls",
  -- github.com/terraform-linters/tflint
  -- "tflint",
  -- github.com/redhat-developer/yaml-language-server
  "yamlls",
})

vim.diagnostic.config({
  -- Alternatively, customize specific options
  virtual_lines = {
    -- Only show virtual line diagnostics for the current cursor line
    current_line = true,
  },
  float = {
    border = "shadow",
  },
})
