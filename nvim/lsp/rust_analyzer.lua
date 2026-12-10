return {
    settings = {
        ["rust-analyzer"] = {
            check = { command = "clippy" },
            cargo = { features = "all" },
            inlayHints = {
                bindingModeHints = { enable = true },
            },
        },
    },
}
