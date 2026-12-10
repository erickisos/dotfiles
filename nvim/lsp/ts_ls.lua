return {
    -- Tiered: prefer the repo/workspace root over the nearest package.json,
    -- so multi-module npm projects don't hoist the LSP root to a submodule.
    -- vim.fs.root() checks each entry across all ancestor dirs before
    -- falling back to the next entry (see :h vim.fs.root).
    root_markers = {
        { ".git", "pnpm-workspace.yaml", "lerna.json", "nx.json", "turbo.json" },
        { "package.json", "jsconfig.json", "tsconfig.json" },
    },
    -- nvim-lspconfig supplies a root_dir callback, which otherwise takes
    -- precedence over our monorepo root_markers above.
    root_dir = function(bufnr, on_dir)
        on_dir(vim.fs.root(bufnr, vim.lsp.config.ts_ls.root_markers)
            or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
            or vim.fn.getcwd())
    end,
    init_options = {
        preferences = {
            includeInlayParameterNameHints = "all",
            includeInlayFunctionParameterTypeHints = true,
            includeInlayVariableTypeHints = true,
        },
    },
}
