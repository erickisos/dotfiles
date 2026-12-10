local M = {}

-- Capture cwd before prompting, so changing windows cannot redirect a task.
function M.compile(cwd)
    vim.ui.input({ prompt = "Compile command: ", completion = "shellcmdline" }, function(command)
        if command and command:match("%S") then
            local task = require("overseer").new_task({ cmd = command, cwd = cwd })
            task:start()
        end
    end)
end

function M.recompile(cwd)
    local tasks = require("overseer").list_tasks({
        filter = function(task) return vim.fs.normalize(task.cwd) == vim.fs.normalize(cwd) end,
    })
    if tasks[1] then
        require("overseer").run_action(tasks[1], "restart")
    else
        vim.notify("No previous task in " .. cwd, vim.log.levels.INFO)
    end
end

return M
