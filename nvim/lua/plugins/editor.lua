return {
    -- Completion
    {
        "saghen/blink.cmp",
        version = "1.*",
        opts = {
            keymap = {
                preset = "default",
                ["<C-j>"] = { "select_next", "fallback" },
                ["<C-k>"] = { "select_prev", "fallback" },
            },
            completion = { documentation = { auto_show = true } },
        },
    },
    -- Task runner (npm/Cargo templates; shell commands for Gradle/Newt)
    {
        "stevearc/overseer.nvim",
        cmd = { "OverseerRun", "OverseerToggle" },
        opts = {},
    },
    -- Clojure REPL integration
    {
        "Olical/conjure",
        ft = { "clojure", "fennel" },
        init = function()
            -- Conjure otherwise enables clients for unrelated languages once loaded.
            vim.g["conjure#filetypes"] = { "clojure", "fennel" }
            vim.g["conjure#mapping#eval_root_form"] = "ed"
            vim.g["conjure#mapping#eval_visual"] = "er"
            vim.g["conjure#mapping#def_word"] = "gg"
            vim.g["conjure#client#clojure#nrepl#mapping#macro_expand_1"] = "m"
            vim.g["conjure#client#clojure#nrepl#mapping#macro_expand_all"] = "M"
            vim.g["conjure#client#clojure#nrepl#mapping#run_current_test"] = "tt"
            vim.g["conjure#client#clojure#nrepl#mapping#run_all_tests"] = "tl"
        end,
    },
    -- Auto-close brackets/quotes
    { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
    -- Git signs and current-line blame.
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {},
        keys = {
            {
                "<leader>gb",
                function() require("gitsigns").blame_line({ full = true }) end,
                desc = "Blame current line",
            },
        },
    },
    -- Keybinding hints popup
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            icons = { mappings = false },
            spec = {
                { "<leader>b", group = "buffer" },
                { "<leader>c", group = "code" },
                { "<leader>f", group = "file" },
                { "<leader>g", group = "git" },
                { "<leader>h", group = "help" },
                { "<leader>m", group = "local / language" },
                { "<leader>o", group = "open" },
                { "<leader>p", group = "project" },
                { "<leader>q", group = "quit" },
                { "<leader>s", group = "search" },
                { "<leader>w", group = "window" },
            },
        },
    },
    -- Fuzzy finder
    {
        "nvim-telescope/telescope.nvim",
        cmd = "Telescope",
        dependencies = {
            "nvim-lua/plenary.nvim",
            { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
        },
        config = function()
            local telescope = require("telescope")
            telescope.setup({
                defaults = {
                    path_display = { "truncate" },
                    -- fd and ripgrep already respect .gitignore. These also
                    -- filter generated directories from non-filesystem pickers.
                    file_ignore_patterns = {
                        "%.git/",
                        "%.gradle/",
                        "build/",
                        "target/",
                        "node_modules/",
                        "dist/",
                        "coverage/",
                    },
                    mappings = {
                        i = {
                            ["<C-j>"] = "move_selection_next",
                            ["<C-k>"] = "move_selection_previous",
                        },
                    },
                },
            })
            telescope.load_extension("fzf")
        end,
    },
}
