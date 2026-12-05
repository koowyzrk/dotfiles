collectgarbage("setpause", 100)
collectgarbage("setstepmul", 500)

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = false,
        signs = false,
      },
      servers = {
        clangd = {
          keys = {
            { "<leader>ch", false },
          },
          cmd = {
            "/usr/bin/clangd",
            "--query-driver=/usr/bin/clang++",
            "--background-index",
            "-j=2",
            "--limit-references=100",
            "--limit-results=100",
            "--header-insertion-decorators=false",
            "--clang-tidy=false",
            "--completion-style=detailed",
            "--function-arg-placeholders=true",
            "--fallback-style=mozilla",
          },
        },
      },
    },
  },
}
