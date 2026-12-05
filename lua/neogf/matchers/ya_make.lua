local function reference_at(line, col)
  local pos = 1
  while pos <= #line do
    local char = line:sub(pos, pos)
    local first, last
    if char == "#" then
      return
    elseif char == '"' or char == "'" then
      local closing = line:find(char, pos + 1, true)
      if not closing then
        return
      end
      first, last = pos + 1, closing - 1
      pos = closing + 1
    elseif char:match("[%s()]") then
      pos = pos + 1
    else
      first, last = line:find([[^[^%s()"'#]+]], pos)
      pos = last + 1
    end
    if first and first <= col and col <= last then
      local token = line:sub(first, last)
      if token:match("^%${[%u_]+}") then
        return token
      end
      return
    end
  end
end

local function resolve(reference, filename, ctx)
  local root = ctx.source_root or vim.fs.root(filename, ".arcadia.root")
  local module = ctx.module_dir
  if not module and vim.fs.basename(filename) == "ya.make" then
    module = vim.fs.dirname(filename)
  end
  local moddir = root and module and vim.fs.relpath(root, module)
  local variables = {
    ARCADIA_ROOT = root,
    ARCADIA_BUILD_ROOT = ctx.build_root,
    MODDIR = moddir,
    CURDIR = module,
    BINDIR = ctx.build_root and moddir and vim.fs.joinpath(ctx.build_root, moddir),
  }
  local unresolved = reference:gsub("%${([%u_]+)}", function(name)
    if variables[name] then
      return ""
    end
  end)
  if unresolved:find("$", 1, true) then
    return
  end
  local path = reference:gsub("%${([%u_]+)}", variables)
  if reference:match("^%${MODDIR}") then
    if not ctx.relative_base then
      return
    end
    path = vim.fs.joinpath(ctx.relative_base, path)
  end
  return vim.fs.normalize(path, { expand_env = false })
end

return function(opts)
  opts = opts or {}
  return function()
    local filename = vim.api.nvim_buf_get_name(0)
    if vim.fs.basename(filename) ~= "ya.make" and vim.bo.filetype ~= "yamake" then
      return false
    end
    local col = vim.api.nvim_win_get_cursor(0)[2] + 1
    local reference = reference_at(vim.api.nvim_get_current_line(), col)
    if not reference then
      return false
    end
    local ctx = opts.context and opts.context(filename) or {}
    local path = resolve(reference, filename, ctx)
    if not path then
      return false
    end
    if not vim.uv.fs_stat(path) then
      local message = ('E447: Can\'t find file "%s" in path'):format(path)
      vim.v.errmsg = message
      vim.api.nvim_echo({ { message, "ErrorMsg" } }, true, {})
      return true
    end
    vim.api.nvim_cmd({ cmd = "edit", args = { path }, magic = { file = false } }, {})
    return true
  end
end
