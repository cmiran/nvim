---@type vim.lsp.Config
return {
  cmd = { "buf", "lsp", "serve", "--log-format=text" },
  filetypes = { "proto", "buf-config" },
  root_markers = { "buf.yaml", ".git" },
}
