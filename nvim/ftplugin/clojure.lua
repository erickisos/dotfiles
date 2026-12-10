-- The remaining Doom-style bindings are configured through Conjure's mapping options.
vim.keymap.set("n", "<localleader>hd", "<cmd>ConjureDocWord<cr>", { buffer = true, desc = "Clojure: documentation" })
vim.keymap.set("n", "<localleader>nr", "<cmd>ConjureCljRefreshChanged<cr>", { buffer = true, desc = "Clojure: refresh changed namespaces" })
vim.keymap.set("n", "<localleader>rb", "<cmd>ConjureLogBuf<cr>", { buffer = true, desc = "Clojure: open Conjure log" })

require("which-key").add({
    { "<localleader>e", group = "eval", buffer = 0 },
    { "<localleader>g", group = "goto", buffer = 0 },
    { "<localleader>h", group = "help", buffer = 0 },
    { "<localleader>n", group = "namespace", buffer = 0 },
    { "<localleader>r", group = "REPL / log", buffer = 0 },
    { "<localleader>t", group = "test", buffer = 0 },
})
