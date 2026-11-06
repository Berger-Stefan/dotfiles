local M = {}
local fallback = vim.fn.stdpath('data') .. '/pyrepl-venv/bin/python'
local state_file = vim.fn.stdpath('state') .. '/python-environments.json'
local saved = {}
if vim.fn.filereadable(state_file) == 1 then
  local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(state_file), '\n'))
  if ok and type(data) == 'table' then saved = data end
end

function M.root(buf)
  local name = vim.api.nvim_buf_get_name(buf or 0)
  local dir = name ~= '' and vim.fs.dirname(name) or vim.fn.getcwd()
  local current = dir
  while current do
    for _, marker in ipairs({ 'pyproject.toml', 'pyrightconfig.json', '.git', '.venv', 'venv' }) do
      if vim.uv.fs_stat(current .. '/' .. marker) then return current end
    end
    local parent = vim.fs.dirname(current)
    if parent == current then break end
    current = parent
  end
  return dir
end

function M.candidates(buf)
  local paths, seen = {}, {}
  local function add(path)
    if path and vim.fn.executable(path) == 1 and not seen[path] then
      seen[path] = true
      table.insert(paths, path)
    end
  end
  local root = M.root(buf)
  add(saved[root])
  local dir = root
  while dir do
    add(dir .. '/.venv/bin/python')
    add(dir .. '/venv/bin/python')
    local parent = vim.fs.dirname(dir)
    if parent == dir then break end
    dir = parent
  end
  if vim.env.VIRTUAL_ENV then add(vim.env.VIRTUAL_ENV .. '/bin/python') end
  add(fallback)
  return paths
end

function M.python(buf)
  return M.candidates(buf)[1] or fallback
end

function M.before_init(params, config)
  local path = params.rootPath or (params.rootUri and vim.uri_to_fname(params.rootUri))
  local buf = vim.api.nvim_get_current_buf()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[b].filetype == 'python' and (not path or M.root(b) == path) then buf = b; break end
  end
  config.settings = config.settings or {}
  config.settings.python = vim.tbl_extend('force', config.settings.python or {}, { pythonPath = M.python(buf) })
end

-- Never block the editor while starting a Python process.
local function check_kernel(python, callback)
  local ok, err = pcall(vim.system, { python, '-c', 'import ipykernel' },
    { text = true, timeout = 10000 }, function(result)
      vim.schedule(function()
        if result.code ~= 0 then
          local message = result.code == 124 and 'Python environment check timed out: ' .. python
            or 'This environment needs ipykernel. Run: uv pip install --python ' .. vim.fn.shellescape(python) .. ' ipykernel'
          vim.notify(message, vim.log.levels.ERROR)
          callback(false)
        else
          callback(true)
        end
      end)
    end)
  if not ok then
    vim.notify('Cannot start Python: ' .. tostring(err), vim.log.levels.ERROR)
    callback(false)
  end
end

function M.kernel(callback, buf)
  local python = M.python(buf)
  check_kernel(python, function(ok)
    if not ok then callback(nil); return end
    local name = 'nvim-env-' .. vim.fn.sha256(python):sub(1, 12)
    local data = vim.env.JUPYTER_DATA_DIR or ((vim.env.XDG_DATA_HOME or (vim.env.HOME .. '/.local/share')) .. '/jupyter')
    local dir = data .. '/kernels/' .. name
    vim.fn.mkdir(dir, 'p')
    vim.fn.writefile({ vim.json.encode({ argv = { python, '-m', 'ipykernel_launcher', '-f', '{connection_file}' }, display_name = python, language = 'python' }) }, dir .. '/kernel.json')
    callback(name)
  end)
end

local selection_generation = 0

function M.select()
  local buf = vim.api.nvim_get_current_buf()
  local root = M.root(buf)
  local function choose(path)
    if not path or path == '' then return end
    path = vim.fn.fnamemodify(vim.fn.expand(path), ':p'):gsub('/$', '')
    if vim.fn.isdirectory(path) == 1 then path = path .. '/bin/python' end
    if vim.fn.executable(path) ~= 1 then
      vim.notify('Python executable not found: ' .. path, vim.log.levels.ERROR)
      return
    end
    selection_generation = selection_generation + 1
    local generation = selection_generation
    check_kernel(path, function(ok)
      if not ok or generation ~= selection_generation then return end
      saved[root] = path
      vim.fn.mkdir(vim.fn.stdpath('state'), 'p')
      vim.fn.writefile({ vim.json.encode(saved) }, state_file)
      for _, client in ipairs(vim.api.nvim_buf_is_valid(buf) and vim.lsp.get_clients({ bufnr = buf }) or {}) do
        if client.name == 'basedpyright' or client.name == 'pyright' then
          client.settings = vim.tbl_deep_extend('force', client.settings or {}, { python = { pythonPath = path } })
          client.config.settings = client.settings
          client:notify('workspace/didChangeConfiguration', { settings = client.settings })
        end
      end
      vim.api.nvim_exec_autocmds('User', { pattern = 'PythonEnvironmentChanged' })
      require('pyrepl').close_repl()
      vim.notify('Python: ' .. path .. '\nSpace j t opens a fresh REPL in this environment.')
    end)
  end
  local choices = M.candidates(buf)
  table.insert(choices, 'Enter another .venv or Python path…')
  vim.ui.select(choices, { prompt = 'Python environment (switching resets the REPL):' }, function(choice)
    if choice == choices[#choices] then
      vim.ui.input({ prompt = 'Environment directory or Python executable: ', default = root .. '/.venv', completion = 'file' }, choose)
    elseif choice then choose(choice) end
  end)
end

return M
