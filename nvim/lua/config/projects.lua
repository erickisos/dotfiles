local M = {}

-- Marker tiers are searched across all ancestors in order. Prefer the Git
-- root, then monorepo/workspace markers, and only then module-level manifests.
-- This prevents a nested build.gradle or package.json from becoming the root.
local project_markers = {
    ".git",
    {
        "pnpm-workspace.yaml",
        "lerna.json",
        "nx.json",
        "turbo.json",
        "settings.gradle",
        "settings.gradle.kts",
    },
    {
        "pom.xml",
        "build.gradle",
        "build.gradle.kts",
        "package.json",
        "jsconfig.json",
        "tsconfig.json",
        "pyproject.toml",
        "Cargo.toml",
    },
}

function M.root(bufnr)
    return vim.fs.root(bufnr or 0, project_markers) or vim.fn.getcwd()
end

-- Discover git projects without blocking Neovim's UI. fd is substantially
-- faster; the find fallback remains available on systems without it.
local function discover_projects(callback)
    local roots = vim.tbl_filter(function(path)
        return vim.fn.isdirectory(path) == 1
    end, { vim.fn.expand("~/Documents"), vim.fn.expand("~/OpenSource") })

    if #roots == 0 then
        callback({})
        return
    end

    local command
    if vim.fn.executable("fd") == 1 then
        command = { "fd", "--hidden", "--no-ignore", "--max-depth", "4", "^\\.git$" }
        vim.list_extend(command, roots)
    else
        command = { "find" }
        vim.list_extend(command, roots)
        vim.list_extend(command, { "-maxdepth", "4", "-name", ".git", "-prune" })
    end

    vim.system(command, { text = true }, function(result)
        vim.schedule(function()
            local seen, projects = {}, {}
            for _, path in ipairs(vim.split(result.stdout or "", "\n", { trimempty = true })) do
                local project = vim.fs.dirname(vim.fs.normalize(path))
                if not seen[project] then
                    seen[project] = true
                    table.insert(projects, project)
                end
            end
            table.sort(projects)

            if result.code ~= 0 and #projects == 0 then
                vim.notify(result.stderr or "Project discovery failed", vim.log.levels.ERROR)
                return
            end
            callback(projects)
        end)
    end)
end

local function pick_project(prompt_title, on_select)
    discover_projects(function(projects)
        if #projects == 0 then
            vim.notify("No projects found", vim.log.levels.INFO)
            return
        end

        local pickers = require("telescope.pickers")
        local finders = require("telescope.finders")
        local conf = require("telescope.config").values
        local actions = require("telescope.actions")
        local action_state = require("telescope.actions.state")

        pickers.new({}, {
            prompt_title = prompt_title,
            finder = finders.new_table({ results = projects }),
            sorter = conf.generic_sorter({}),
            previewer = false,
            attach_mappings = function(prompt_bufnr)
                actions.select_default:replace(function()
                    local selection = action_state.get_selected_entry()
                    if not selection then
                        return
                    end
                    actions.close(prompt_bufnr)
                    on_select(selection[1])
                end)
                return true
            end,
        }):find()
    end)
end

function M.find_in_other()
    pick_project("Find file in project", function(project)
        vim.api.nvim_set_current_dir(project)
        require("telescope.builtin").find_files({ cwd = project })
    end)
end

function M.switch()
    pick_project("Switch project", function(project)
        -- Keep project commands rooted here even if the file picker is cancelled.
        vim.cmd("hide enew")
        vim.api.nvim_set_current_dir(project)
        require("telescope.builtin").find_files({ cwd = project })
        vim.notify("Project: " .. project, vim.log.levels.INFO)
    end)
end

return M
