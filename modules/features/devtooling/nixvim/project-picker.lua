-- <leader>op: Snacks project picker with per-project layout persistence.
--
-- Picking a project opens it in a new tabpage with a tab-local cwd
-- (:tcd). If a state file exists for that project, the previous window
-- layout (tabs > splits > buffers, incl. cursor positions) is restored;
-- otherwise a Snacks files picker opens in the project root.
--
-- State: stdpath('state')/project_picker/<sha256(cwd)>.json
--   { cwd, saved_at, tabs = { { layout = <winlayout tree> }, ... } }
-- Layout tree leaves hold buffer specs instead of window ids:
--   { kind = "file", path, cursor = { line, col } }
--   { kind = "oil", path } | { kind = "terminal" } | { kind = "empty" }
--
-- Limitations (v1): window sizes are not restored (splits come back
-- equal-sized), terminal scrollback is not restored (a fresh terminal
-- is opened in its place).

local M = {}

local home = vim.uv.os_homedir()
-- Search roots with the max depth of project directories below the root:
-- $HOME projects sit directly under ~, ~/sw groups them by category
-- (sw/go/<proj>, sw/rust/<proj>, ...), hence depth 2 there.
local roots = {
  { path = home, depth = 0 },
  { path = home .. "/sw", depth = 1 },
}
local extra_projects = { home .. "/.config/home-manager" }

local function norm(dir)
  return (dir:gsub("/+$", ""))
end

local function state_dir()
  local dir = vim.fn.stdpath("state") .. "/project_picker"
  vim.fn.mkdir(dir, "p")
  return dir
end

local function state_file(cwd)
  return state_dir() .. "/" .. vim.fn.sha256(cwd) .. ".json"
end

local function read_state(cwd)
  local f = io.open(state_file(cwd), "r")
  if not f then
    return nil
  end
  local data = f:read("*a")
  f:close()
  local ok, decoded = pcall(vim.json.decode, data)
  return ok and decoded or nil
end

local function write_state(cwd, tabs)
  local f = io.open(state_file(cwd), "w")
  if f then
    f:write(vim.json.encode({ cwd = cwd, saved_at = os.time(), tabs = tabs }))
    f:close()
  end
end

local function buf_spec(win)
  local buf = vim.api.nvim_win_get_buf(win)
  local buftype = vim.bo[buf].buftype
  local name = vim.api.nvim_buf_get_name(buf)
  if buftype == "terminal" then
    return { kind = "terminal" }
  end
  if name:sub(1, 6) == "oil://" then
    return { kind = "oil", path = name:sub(7) }
  end
  if buftype == "" and name ~= "" then
    return { kind = "file", path = name, cursor = vim.api.nvim_win_get_cursor(win) }
  end
  return { kind = "empty" }
end

local function serialize(node)
  if node[1] == "leaf" then
    return { "leaf", buf_spec(node[2]) }
  end
  local children = {}
  for i, child in ipairs(node[2]) do
    children[i] = serialize(child)
  end
  return { node[1], children }
end

local function is_empty_layout(node)
  return node[1] == "leaf" and node[2].kind == "empty"
end

local function save_all()
  local by_cwd = {}
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local ok, cwd = pcall(vim.fn.getcwd, -1, tab)
    if ok and cwd then
      local layout = serialize(vim.fn.winlayout(tab))
      if not is_empty_layout(layout) then
        by_cwd[cwd] = by_cwd[cwd] or {}
        table.insert(by_cwd[cwd], { layout = layout })
      end
    end
  end
  for cwd, tabs in pairs(by_cwd) do
    write_state(cwd, tabs)
  end
end

local function open_spec(spec)
  if not spec then
    return
  end
  if spec.kind == "file" then
    if vim.fn.filereadable(spec.path) == 1 then
      vim.cmd.edit(vim.fn.fnameescape(spec.path))
      if spec.cursor then
        pcall(vim.api.nvim_win_set_cursor, 0, spec.cursor)
      end
    end
  elseif spec.kind == "oil" then
    if vim.fn.exists(":Oil") == 2 then
      pcall(vim.cmd.Oil, vim.fn.fnameescape(spec.path))
    else
      vim.cmd.edit(vim.fn.fnameescape(spec.path))
    end
  elseif spec.kind == "terminal" then
    vim.cmd.terminal()
  end
  -- "empty": the window created by the split is already empty
end

local function restore(node)
  if node[1] == "leaf" then
    open_spec(node[2])
    return
  end
  local first = vim.api.nvim_get_current_win()
  for i, child in ipairs(node[2]) do
    if i > 1 then
      -- col = vertical stack (horizontal splits), row = side-by-side
      vim.cmd(node[1] == "col" and "split" or "vsplit")
    end
    restore(child)
  end
  vim.api.nvim_set_current_win(first)
end

local function find_tab(cwd)
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local ok, tab_cwd = pcall(vim.fn.getcwd, -1, tab)
    if ok and tab_cwd == cwd then
      return tab
    end
  end
end

local function open_project(dir)
  dir = norm(dir)
  local existing = find_tab(dir)
  if existing then
    vim.api.nvim_set_current_tabpage(existing)
    return
  end

  vim.cmd.tabnew()
  vim.cmd.tcd(vim.fn.fnameescape(dir))

  local state = read_state(dir)
  if state and state.tabs and #state.tabs > 0 then
    -- Force split directions so restore order is deterministic
    -- regardless of the user's splitright/splitbelow settings.
    local prev_right = vim.opt.splitright:get()
    local prev_below = vim.opt.splitbelow:get()
    vim.opt.splitright = true
    vim.opt.splitbelow = true
    for i, tab in ipairs(state.tabs) do
      if i > 1 then
        vim.cmd.tabnew()
        vim.cmd.tcd(vim.fn.fnameescape(dir))
      end
      restore(tab.layout)
    end
    vim.opt.splitright = prev_right
    vim.opt.splitbelow = prev_below
  else
    Snacks.picker.files({ cwd = dir })
  end
end

local function has_state(dir)
  return vim.fn.filereadable(state_file(dir)) == 1
end

function M.open()
  local seen, items = {}, {}
  local function add(dir)
    dir = dir and norm(dir)
    if dir and not seen[dir] then
      seen[dir] = true
      -- Label relative to $HOME (disambiguates sw/go/cider-cli vs
      -- sw/rust/cider-cli); dot-dirs (extras) fall back to basename.
      local label = dir:sub(#home + 2)
      if label:sub(1, 1) == "." or label == "" then
        label = vim.fn.fnamemodify(dir, ":t")
      end
      items[#items + 1] = {
        file = dir,
        text = label .. (has_state(dir) and "  ↺" or ""),
      }
    end
  end

  local function scan(dir, depth)
    for name, typ in vim.fs.dir(dir) do
      local path = dir .. "/" .. name
      -- .git may be a file (worktree/submodule), hence fs_stat, not isdirectory
      if typ == "directory" and vim.uv.fs_stat(path .. "/.git") then
        add(path)
      elseif depth > 0 and typ == "directory" and name:sub(1, 1) ~= "." then
        scan(path, depth - 1)
      end
    end
  end

  for _, root in ipairs(roots) do
    scan(root.path, root.depth)
  end
  for _, dir in ipairs(extra_projects) do
    add(dir)
  end
  table.sort(items, function(a, b)
    return a.text < b.text
  end)

  Snacks.picker.pick({
    title = "Projects",
    finder = function()
      return items
    end,
    confirm = function(picker, item)
      picker:close()
      if item and item.file then
        open_project(item.file)
      end
    end,
  })
end

local grp = vim.api.nvim_create_augroup("ProjectPicker", { clear = true })
vim.api.nvim_create_autocmd("TabLeave", { group = grp, callback = save_all })
vim.api.nvim_create_autocmd("VimLeavePre", { group = grp, callback = save_all })

M.open_project = open_project
ProjectPicker = M
