return {
    on_init = function(client)
        local root = client.workspace_folders and client.workspace_folders[1].name
        local has_project_config = root
            and root ~= vim.fn.stdpath("config")
            and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc"))

        if has_project_config then
            return
        end

        client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
            runtime = {
                version = "LuaJIT",
                path = { "lua/?.lua", "lua/?/init.lua" },
            },
            workspace = {
                checkThirdParty = false,
                library = { vim.env.VIMRUNTIME },
            },
        })
    end,
    settings = {
        Lua = {
            telemetry = { enable = false },
        },
    },
}
