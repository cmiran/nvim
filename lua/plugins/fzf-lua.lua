return {
  -- github.com/ibhagwan/fzf-lua
  "ibhagwan/fzf-lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
    { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Files" },
    { "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Grep" },
    { "<leader>fr", "<cmd>FzfLua oldfiles<cr>", desc = "Recent files" },
    { "<leader>fv", "<cmd>FzfLuaGrepVisual<cr>", desc = "Visual selection", mode = { "n", "v" } },
    { "<leader>fw", "<cmd>FzfLua grep_cword<cr>", desc = "Word under cursor" },
    { "<leader>fW", "<cmd>FzfLua grep_cWORD<cr>", desc = "String under cursor" },
    { "gd", "<cmd>FzfLua lsp_definitions<cr>", desc = "Lsp definition" },
    { "gD", "<cmd>FzfLua lsp_declaration<cr>", desc = "Lsp declaration" },
    { "gi", "<cmd>FzfLua lsp_implementations<cr>", desc = "Lsp implementation" },
    {
      "gr",
      function()
        require("fzf-lua").lsp_references({
          winopts = {
            height = 0.75,
            width = 0.85,
            row = 0.5,
            col = 0.5,
            border = "shadow",
            preview = {
              layout = "vertical", -- "horizontal", "vertical", or "flex"
              vertical = "down:55%",
              border = "shadow",
            },
          },
        })
      end,
      desc = "LSP references",
    },
    {
      "gr",
      function()
        require("fzf-lua").lsp_references({
          winopts = {
            height = 0.75,
            width = 0.85,
            row = 0.5,
            col = 0.5,
            border = "shadow",
            preview = {
              layout = "vertical", -- "horizontal", "vertical", or "flex"
              vertical = "down:55%",
              border = "shadow",
            },
          },
        })
      end,
      desc = "LSP references",
    },
    -- { "gr", "<cmd>FzfLua lsp_references<cr>", desc = "references" },
    { "gt", "<cmd>FzfLua lsp_typedefs<cr>", desc = "Lsp type Definition" },
    {
      "<leader>ca",
      function()
        require("fzf-lua").lsp_code_actions({
          winopts = {
            height = 0.1,
            width = 1,
            row = 0,
            col = 0,
            border = "shadow",
          },
        })
      end,
      desc = "Action",
      mode = { "n", "v" },
    },
    { "<leader>lf", "<cmd>FzfLua lsp_finder", desc = "Find all" },
    { "<leader>ls", "<cmd>FzfLua lsp_document_symbols<cr>", desc = "Find document symbols" },
    { "<leader>lw", "<cmd>FzfLua lsp_live_workspace_symbols<cr>", desc = "Find workspace symbols" },
  },
  opts = {
    "ivy",
    fzf_colors = true,
    fzf_opts = {
      ["--no-scrollbar"] = true,
    },
    winopts = {
      backdrop = 100,
      border = "shadow",
      col = 0.5,
      row = 0.5,
      height = 0.85,
      width = 0.85,
      preview = {
        border = "shadow",
        layout = "vertical",
        number = false,
        scrollbar = false,
      },
    },
  },
}
