-- tasks.lua — a tiny task runner for Neovim
-- Place at: ~/.config/nvim/lua/tasks.lua
-- Enable by adding to init.lua:  require("tasks")
-- Run with:  :Tasks   (or map a key — see bottom)

local M = {}

-- Search upward from the current file (or cwd) for a .tasks.lua file.
local function find_tasks_file()
  local start = vim.fn.expand("%:p:h")
  if start == "" then start = vim.fn.getcwd() end
  return vim.fs.find(".tasks.lua", {
    upward = true,
    path = start,
    stop = vim.fn.expand("~"),
  })[1]
end

function M.run()
  local file = find_tasks_file()
  if not file then
    vim.notify(".tasks.lua not found", vim.log.levels.WARN)
    return
  end

  -- The file is plain Lua that returns a table, so just execute it.
  local ok, tasks = pcall(dofile, file)
  if not ok or type(tasks) ~= "table" then
    vim.notify("Could not load .tasks.lua", vim.log.levels.ERROR)
    return
  end

  local names = vim.tbl_keys(tasks)
  table.sort(names)

  local root = vim.fs.dirname(file)

  vim.ui.select(names, { prompt = "Run task" }, function(choice)
    if not choice then return end
    -- Open a terminal split and run the command from the project root.
    vim.cmd("botright new")
    vim.fn.termopen(tasks[choice], { cwd = root })
    vim.cmd("startinsert")
  end)
end

vim.api.nvim_create_user_command("Tasks", M.run, {})

-- Optional keymap:
vim.keymap.set("n", "<C-r>", M.run, { desc = "Run a task" })

return M

