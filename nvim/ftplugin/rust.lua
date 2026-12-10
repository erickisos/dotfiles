-- Use Overseer's existing Cargo templates; no custom Cargo runner or test discovery.
local tasks = {
    bb = "build", bB = "bench", bc = "check", bC = "clippy",
    bd = "doc", bD = "doc --open", bf = "fmt", br = "run", ta = "test",
}
for suffix, task in pairs(tasks) do
    vim.keymap.set("n", "<localleader>" .. suffix,
        "<cmd>OverseerRun cargo\\ " .. task:gsub(" ", "\\ ") .. "<cr>",
        { buffer = true, desc = "cargo " .. task })
end

require("which-key").add({
    { "<localleader>b", group = "build", buffer = 0 },
    { "<localleader>t", group = "test", buffer = 0 },
})
