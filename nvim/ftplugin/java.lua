local jdtls = require("jdtls")

-- Search marker tiers across all ancestors in order. A Git root always wins
-- over nested Gradle/Maven markers, keeping one JDTLS server and classpath for
-- the whole multi-module repository.
local root_dir = vim.fs.root(0, {
    ".git",
    { "gradlew", "mvnw", "settings.gradle", "settings.gradle.kts" },
    { "pom.xml", "build.gradle", "build.gradle.kts" },
}) or vim.fn.getcwd()

-- Include a short hash so projects with the same directory name never share
-- JDTLS indexes. Mason's wrapper chooses the correct launcher for the platform.
local project_id = vim.fs.basename(root_dir) .. "-" .. vim.fn.sha256(root_dir):sub(1, 8)
local workspace = vim.fs.joinpath(vim.fn.stdpath("data"), "jdtls-workspace", project_id)

local config = {
    name = "jdtls",
    capabilities = require("blink.cmp").get_lsp_capabilities(),
    cmd = { "jdtls", "-data", workspace },
    root_dir = root_dir,
    settings = {
        java = {
            eclipse = { downloadSources = true },
            maven = { downloadSources = true },
            configuration = { updateBuildConfiguration = "interactive" },
            implementationsCodeLens = { enabled = true },
            referencesCodeLens = { enabled = true },
            format = {
                enabled = true,
                settings = {
                    url = vim.fn.expand("~/IDEAJavaFormatter.xml"),
                    profile = "Default",
                },
            },
        },
    },
}

jdtls.start_or_attach(config)

local function restart_jdtls()
    local bufnr = vim.api.nvim_get_current_buf()
    local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "jdtls" })
    local buffers = { [bufnr] = true }

    for _, client in ipairs(clients) do
        -- Stopping the shared client detaches every buffer in this project.
        for attached_bufnr in pairs(client.attached_buffers) do
            buffers[attached_bufnr] = true
        end
        client:stop(true)
    end

    vim.defer_fn(function()
        for attached_bufnr in pairs(buffers) do
            if vim.api.nvim_buf_is_loaded(attached_bufnr) then
                vim.api.nvim_buf_call(attached_bufnr, function()
                    jdtls.start_or_attach(config)
                end)
            end
        end
    end, 100)
end

vim.keymap.set("n", "<localleader>c", "<cmd>JdtCompile<cr>", { buffer = true, desc = "Java: compile" })
vim.keymap.set("n", "<localleader>u", "<cmd>JdtUpdateConfig<cr>", { buffer = true, desc = "Java: update project configuration" })
vim.keymap.set("n", "<localleader>R", restart_jdtls, { buffer = true, desc = "Java: restart language server" })
