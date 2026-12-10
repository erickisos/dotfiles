-- Keymaps
local map = vim.keymap.set
local projects = require("config.projects")
local tasks = require("config.tasks")

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
    callback = function(ev)
        local bindings = {
            { "gd", vim.lsp.buf.definition, "Go to definition" },
            { "gD", vim.lsp.buf.declaration, "Go to declaration" },
            { "gr", vim.lsp.buf.references, "References" },
            { "gi", vim.lsp.buf.implementation, "Go to implementation" },
            { "K", vim.lsp.buf.hover, "Documentation" },
            { "<leader>cd", vim.lsp.buf.definition, "Go to definition" },
            { "<leader>cD", vim.lsp.buf.references, "References" },
            { "<leader>ci", vim.lsp.buf.implementation, "Go to implementation" },
            { "<leader>ct", vim.lsp.buf.type_definition, "Go to type definition" },
            { "<leader>ck", vim.lsp.buf.hover, "Documentation" },
            { "<leader>cr", vim.lsp.buf.rename, "Rename symbol" },
        }
        for _, binding in ipairs(bindings) do
            map("n", binding[1], binding[2], { buffer = ev.buf, desc = binding[3] })
        end
        map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { buffer = ev.buf, desc = "Code action" })
        map({ "n", "x" }, "<leader>cf", vim.lsp.buf.format, { buffer = ev.buf, desc = "Format buffer/selection" })
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        map("n", "<leader>co", client and client.name == "jdtls" and require("jdtls").organize_imports or function()
            vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" }, diagnostics = {} }, apply = true })
        end, { buffer = ev.buf, desc = "Organize imports" })
    end,
})

map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous diagnostic" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })

local function buffer_dir()
    local name = vim.api.nvim_buf_get_name(0)
    return name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
end

local function find_project_files()
    require("telescope.builtin").find_files({ cwd = projects.root() })
end

local function find_buffer_files()
    local cwd = buffer_dir()
    require("telescope.builtin").find_files({
        cwd = cwd,
        prompt_title = "Find file — Ctrl-n to create",
        attach_mappings = function(prompt_bufnr, telescope_map)
            local actions = require("telescope.actions")
            local action_state = require("telescope.actions.state")

            local function edit_prompt()
                local name = action_state.get_current_line()
                if name == "" then
                    return
                end

                actions.close(prompt_bufnr)
                local path = name:sub(1, 1) == "~" and vim.fn.expand(name)
                    or name:sub(1, 1) == "/" and name
                    or vim.fs.joinpath(cwd, name)
                vim.cmd.edit(vim.fn.fnameescape(vim.fs.normalize(path)))
            end

            telescope_map("i", "<C-n>", edit_prompt)
            telescope_map("n", "<C-n>", edit_prompt)
            return true
        end,
    })
end

local function search_project()
    require("telescope.builtin").live_grep({ cwd = projects.root() })
end

-- Doom's file, buffer and search menus.
map("n", "<leader><space>", find_project_files, { desc = "Find file in project" })
map("n", "<leader>pf", find_project_files, { desc = "Find file in project" })
for _, key in ipairs({ "<leader>.", "<leader>ff", "<leader>fF" }) do
    map("n", key, find_buffer_files, { desc = "Find file from here" })
end
for _, key in ipairs({ "<leader>,", "<leader>bb" }) do
    map("n", key, "<cmd>Telescope buffers<cr>", { desc = "Switch buffer" })
end
for _, key in ipairs({ "<leader>`", "<leader>bl" }) do
    map("n", key, "<C-^>", { desc = "Switch to alternate buffer" })
end
map("n", "<leader>/", search_project, { desc = "Search project" })
map("n", "<leader>sp", search_project, { desc = "Search project" })
map("n", "<leader>*", function()
    require("telescope.builtin").grep_string({ cwd = projects.root() })
end, { desc = "Search word in project" })
for _, key in ipairs({ "<leader>ss", "<leader>sb" }) do
    map("n", key, "<cmd>Telescope current_buffer_fuzzy_find<cr>", { desc = "Search buffer" })
end
map("n", "<leader>sd", function()
    require("telescope.builtin").live_grep({ cwd = buffer_dir() })
end, { desc = "Search current directory" })
map("n", "<leader>si", "<cmd>Telescope lsp_document_symbols<cr>", { desc = "Document symbols" })
map("n", "<leader>cj", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", { desc = "Workspace symbols" })
map("n", "<leader>'", "<cmd>Telescope resume<cr>", { desc = "Resume last search" })
map("n", "<leader>fr", "<cmd>Telescope oldfiles<cr>", { desc = "Recent files" })
map("n", "<leader>fp", function()
    require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Find file in Neovim config" })
map("n", "<leader>cx", "<cmd>Telescope diagnostics<cr>", { desc = "List diagnostics" })
map("n", "<leader>hh", "<cmd>Telescope help_tags<cr>", { desc = "Neovim help" })
for _, key in ipairs({ "<leader>fs", "<leader>bs" }) do
    map("n", key, "<cmd>write<cr>", { desc = "Save buffer" })
end
map("n", "<leader>bS", "<cmd>wall<cr>", { desc = "Save all buffers" })
for _, key in ipairs({ "<leader>bn", "<leader>b]" }) do
    map("n", key, "<cmd>bnext<cr>", { desc = "Next buffer" })
end
for _, key in ipairs({ "<leader>bp", "<leader>b[" }) do
    map("n", key, "<cmd>bprevious<cr>", { desc = "Previous buffer" })
end
for _, key in ipairs({ "<leader>bd", "<leader>bk" }) do
    map("n", key, "<cmd>confirm bdelete<cr>", { desc = "Delete buffer" })
end
map("n", "<leader>bN", "<cmd>enew<cr>", { desc = "New buffer" })
map("n", "<leader>qq", "<cmd>confirm qall<cr>", { desc = "Quit Neovim" })
for key, relative in pairs({ ["<leader>fy"] = false, ["<leader>fY"] = true }) do
    map("n", key, function()
        local path = vim.api.nvim_buf_get_name(0)
        if path == "" then
            vim.notify("This buffer has no file path", vim.log.levels.INFO)
            return
        end
        if relative then
            path = vim.fs.relpath(projects.root(), path) or path
        end
        vim.fn.setreg("+", path)
    end, { desc = relative and "Copy project-relative file path" or "Copy file path" })
end

-- Doom-style project navigation: <leader>p f/F/p
map("n", "<leader>pF", projects.find_in_other, { desc = "Find file (different project)" })
map("n", "<leader>pp", projects.switch, { desc = "Switch project" })

-- Window navigation
map("n", "<leader>wv",    "<C-w>v",     { desc = "Split vertical" })
map("n", "<leader>ws",    "<C-w>s",     { desc = "Split horizontal" })
map("n", "<leader>wc",    ":close<CR>", { desc = "Close window" })
map("n", "<leader>wd",    "<cmd>close<cr>", { desc = "Close window" })
map("n", "<leader>wo",    "<C-w>o",     { desc = "Close other windows" })
map("n", "<leader>w<C-o>","<C-w>o",     { desc = "Close other windows" })
map("n", "<leader>wh",    "<C-w>h",     { desc = "Go left" })
map("n", "<leader>wl",    "<C-w>l",     { desc = "Go right" })
map("n", "<leader>wj",    "<C-w>j",     { desc = "Go down" })
map("n", "<leader>wk",    "<C-w>k",     { desc = "Go up" })
map("n", "<leader>wH",    "<C-w>H",     { desc = "Move window to far left" })
map("n", "<leader>wJ",    "<C-w>J",     { desc = "Move window to bottom" })
map("n", "<leader>wK",    "<C-w>K",     { desc = "Move window to top" })
map("n", "<leader>wL",    "<C-w>L",     { desc = "Move window to far right" })

-- Open menu
map("n", "<leader>ot", ":terminal<CR>", { desc = "Open terminal" })

map("n", "<leader>cc", function() tasks.compile(vim.fn.getcwd()) end, { desc = "Compile (shell command)" })
map("n", "<leader>pc", function() tasks.compile(projects.root()) end, { desc = "Compile in project" })
map("n", "<leader>cC", function() tasks.recompile(vim.fn.getcwd()) end, { desc = "Recompile" })
map("n", "<leader>pC", function() tasks.recompile(projects.root()) end, { desc = "Repeat project command" })
map("n", "<leader>pR", function()
    local root = projects.root()
    require("overseer").run_task({ cwd = root, search_params = { dir = root, filetype = vim.bo.filetype } })
end, { desc = "Run project task" })
map("n", "<leader>ol", "<cmd>OverseerToggle<cr>", { desc = "Toggle task list" })
