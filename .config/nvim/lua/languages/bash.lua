vim.lsp.enable(
  "bashls",
    {
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
      -- cmd = {
      --   "bash-language-server",
      -- },
      filetypes = {
        "sh",
      },
    }
  )
