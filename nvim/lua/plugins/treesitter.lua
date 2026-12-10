return {
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local treesitter = require("nvim-treesitter")
            treesitter.setup({})
            -- Asynchronous, and a no-op for parsers that are already installed.
            treesitter.install({
                "lua", "javascript", "typescript", "tsx", "java", "groovy",
                "yaml", "json", "python", "rust", "clojure",
            })
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
                pattern = {
                    "lua", "javascript", "javascriptreact", "typescript", "typescriptreact",
                    "java", "groovy", "yaml", "json", "jsonc", "python", "rust", "clojure",
                },
                callback = function(ev)
                    -- A first launch may still be installing this buffer's parser.
                    if pcall(vim.treesitter.start, ev.buf) then
                        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end,
            })
        end,
    },
}
