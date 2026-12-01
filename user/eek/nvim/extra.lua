-- Options that are append-only: assigning through `vim.opt` replaces the
-- whole value, so the built-in defaults are kept by appending here instead.
vim.opt.shortmess:append("c")
vim.opt.diffopt:append("linematch:60")

-- Statusline ---------------------------------------------------------------

local severity = vim.diagnostic.severity

function _G.eek_statusline()
  local mode = vim.api.nvim_get_mode().mode
  local file = vim.fn.expand("%:t")
  if file == "" then
    file = "[No Name]"
  end
  if vim.bo.modified then
    file = file .. " [+]"
  end

  local counts = vim.diagnostic.count(0)
  local errors = counts[severity.ERROR] or 0
  local warnings = counts[severity.WARN] or 0

  local parts = { " " .. mode, " " .. file }
  if errors > 0 or warnings > 0 then
    parts[#parts + 1] = string.format(" E:%d W:%d", errors, warnings)
  end
  parts[#parts + 1] = " %l:%c "
  parts[#parts + 1] = "%="
  parts[#parts + 1] = " %y "
  return table.concat(parts)
end

-- lazygit ------------------------------------------------------------------

local function lazygit_available()
  if vim.fn.executable("lazygit") == 0 then
    vim.notify("lazygit is not available on PATH", vim.log.levels.WARN)
    return false
  end
  return true
end

local function buffer_root()
  if vim.bo.buftype ~= "" then
    return nil
  end
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return nil
  end
  return vim.fs.root(name, ".git")
end

_G.eek_git = {
  open_repository = function()
    if not lazygit_available() then
      return
    end
    -- Pass the current buffer's repository so lazygit does not depend on Neovim's cwd.
    require("lazygit").lazygit(buffer_root())
  end,

  open_current_file = function()
    if not lazygit_available() then
      return
    end
    if buffer_root() == nil then
      vim.notify("current buffer is not in a git repository", vim.log.levels.WARN)
      return
    end
    vim.cmd("LazyGitCurrentFile")
  end,
}

-- zk -----------------------------------------------------------------------

local function zk_notebook_root()
  local ok, util = pcall(require, "zk.util")
  if not ok then
    return nil
  end
  return util.notebook_root(vim.fn.expand("%:p"))
end

local function with_notebook(fn)
  return function()
    local root = zk_notebook_root()
    if root == nil then
      vim.notify("not in a zk notebook", vim.log.levels.WARN)
      return
    end
    fn(root)
  end
end

_G.eek_zk = {
  new = with_notebook(function(root)
    local title = vim.fn.input("Note title: ")
    if title == "" then
      return
    end
    vim.cmd("ZkNew { notebook_path = " .. vim.fn.string(root) .. ", title = " .. vim.fn.string(title) .. " }")
  end),

  notes_by_modified = with_notebook(function(root)
    vim.cmd("ZkNotes { notebook_path = " .. vim.fn.string(root) .. ", sort = { 'modified' } }")
  end),

  tags = with_notebook(function(root)
    vim.cmd("ZkTags { notebook_path = " .. vim.fn.string(root) .. " }")
  end),

  search = with_notebook(function(root)
    local query = vim.fn.input("Search notes: ")
    if query == "" then
      return
    end
    vim.cmd("ZkMatch { notebook_path = " .. vim.fn.string(root) .. ", match = { " .. vim.fn.string(query) .. " } }")
  end),

  search_selection = with_notebook(function(root)
    vim.cmd("'<,'>ZkMatch { notebook_path = " .. vim.fn.string(root) .. " }")
  end),
}
