return {
    -- Colorscheme
    {
        "tomasr/molokai",
        lazy = false,
        priority = 1000,
        config = function()
            vim.cmd.colorscheme("molokai")
        end,
    },
    -- Doom-inspired modeline: flat sections, one global bar, no icon-font dependency.
    {
        "nvim-lualine/lualine.nvim",
        event = "VeryLazy",
        opts = {
            options = {
                icons_enabled = false,
                globalstatus = true,
                component_separators = "",
                section_separators = "",
                theme = {
                    normal = {
                        a = { fg = "#272822", bg = "#66d9ef", gui = "bold" },
                        b = { fg = "#a6e22e", bg = "#30312b" },
                        c = { fg = "#f8f8f2", bg = "#272822" },
                    },
                    insert = { a = { fg = "#272822", bg = "#a6e22e", gui = "bold" } },
                    visual = { a = { fg = "#272822", bg = "#ae81ff", gui = "bold" } },
                    replace = { a = { fg = "#272822", bg = "#f92672", gui = "bold" } },
                    command = { a = { fg = "#272822", bg = "#e6db74", gui = "bold" } },
                    inactive = {
                        a = { fg = "#75715e", bg = "#272822" },
                        b = { fg = "#75715e", bg = "#272822" },
                        c = { fg = "#75715e", bg = "#272822" },
                    },
                },
            },
            sections = {
                lualine_a = { "mode" },
                lualine_b = {
                    "branch",
                    { "diff", symbols = { added = "+", modified = "~", removed = "-" } },
                },
                lualine_c = {
                    { "filename", path = 1, symbols = { modified = "[+]", readonly = "[RO]" } },
                },
                lualine_x = {
                    { "diagnostics", sources = { "nvim_diagnostic" }, symbols = { error = "E:", warn = "W:", info = "I:", hint = "H:" } },
                },
                lualine_y = { "filetype" },
                lualine_z = { "location" },
            },
        },
    },
    -- Animated cursor trail (toggle with :SmearCursorToggle).
    { "sphamba/smear-cursor.nvim", event = "VeryLazy", opts = { enabled = true } },
}
