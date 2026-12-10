-- LSP (built-in — jdtls excluded, handled by nvim-jdtls via ftplugin/java.lua)
vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
vim.lsp.enable({ "lua_ls", "ts_ls", "pyright", "rust_analyzer" })
