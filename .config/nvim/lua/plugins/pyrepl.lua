local editor_win

local function repl_window()
  local chan = require("pyrepl.core").get_chan()
  if not chan then return end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.b[buf].terminal_job_id == chan then return win end
  end
end

local opening = false
local generation = 0

local function show_repl(focus)
  if opening then
    generation = generation + 1
    opening = false
    return
  end
  local origin = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  local function finish(kernel)
    local pyrepl = require("pyrepl")
    if not vim.api.nvim_win_is_valid(origin) or vim.api.nvim_get_current_win() ~= origin then return end
    pyrepl.open_repl(kernel and { "--kernel", kernel } or {})
    local win = repl_window()
    if win then
      vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], {
        buffer = vim.api.nvim_win_get_buf(win),
        desc = "Terminal normal mode",
      })
      if focus then
        vim.api.nvim_set_current_win(win)
        vim.cmd.startinsert()
      end
    end
  end
  if require("pyrepl.core").get_chan() then
    finish()
  else
    opening = true
    generation = generation + 1
    local request = generation
    require("user.python_env").kernel(function(kernel)
      if request ~= generation then return end
      opening = false
      if kernel then finish(kernel) end
    end, buf)
  end
end

local function return_to_editor()
  vim.cmd.stopinsert()
  if editor_win and vim.api.nvim_win_is_valid(editor_win) then
    vim.api.nvim_set_current_win(editor_win)
  else
    vim.cmd.wincmd("p")
  end
end

local function toggle_repl()
  local win = repl_window()
  if win then
    if vim.api.nvim_get_current_win() == win then return_to_editor() end
    require("pyrepl").hide_repl()
  else
    editor_win = vim.api.nvim_get_current_win()
    show_repl()
  end
end

local function toggle_focus()
  local win = repl_window()
  if win and vim.api.nvim_get_current_win() == win then
    return_to_editor()
  else
    editor_win = vim.api.nvim_get_current_win()
    if win then
      vim.api.nvim_set_current_win(win)
      vim.cmd.startinsert()
    else
      show_repl(true)
    end
  end
end

return {
  "dangooddd/pyrepl.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {
    python_path = vim.fn.stdpath("data") .. "/pyrepl-venv/bin/python",
    preferred_kernel = "nvim-pyrepl",
    image_provider = "placeholders",
    split_horizontal = false,
    split_ratio = 0.5,
    jupytext_hook = false,
  },
  config = function(_, opts)
    require("pyrepl").setup(opts)
    vim.api.nvim_create_autocmd("User", {
      group = vim.api.nvim_create_augroup("PythonReplEnvironment", { clear = true }),
      pattern = "PythonEnvironmentChanged",
      callback = function()
        generation = generation + 1
        opening = false
      end,
    })
  end,
  keys = {
    { "<leader>je", function() require("user.python_env").select() end, desc = "Select environment" },
    { "<leader>jt", toggle_repl, desc = "Show/hide REPL" },
    { "<C-g>", toggle_focus, mode = { "n", "i", "t" }, desc = "Jump REPL / editor" },
    { "<leader>jf", toggle_focus, desc = "Jump REPL / editor (Ctrl+g)" },
    { "<leader>jc", "<cmd>PyreplClose<cr>", desc = "Close REPL" },
    { "<leader>jl", "<cmd>PyreplSendCell<cr>", desc = "Run cell" },
    { "<leader>jb", "<cmd>PyreplSendBuffer<cr>", desc = "Run buffer" },
    { "<leader>jv", ":<C-u>PyreplSendVisual<cr>", mode = "x", desc = "Run selection" },
    { "<leader>jn", "<cmd>PyreplStepCellForward<cr>", desc = "Next cell" },
    { "<leader>jp", "<cmd>PyreplStepCellBackward<cr>", desc = "Previous cell" },
    { "<leader>ji", "<cmd>PyreplOpenImageHistory<cr>", desc = "Image history" },
  },
  cmd = { "PyreplOpen", "PyreplToggle", "PyreplSendCell", "PyreplSendBuffer", "PyreplOpenImageHistory" },
}
