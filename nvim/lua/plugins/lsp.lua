return {
    { "williamboman/mason.nvim", opts = {} },
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
        opts = {
            ensure_installed = { "lua_ls", "ts_ls", "pyright", "rust_analyzer", "jdtls" },
            automatic_enable = false,
        },
    },
    { "mfussenegger/nvim-jdtls", ft = "java" },
}
