local M = {}

---@param message string
---@return boolean handled
function M.error(message)
	vim.v.errmsg = message
	vim.api.nvim_echo({ { message, "ErrorMsg" } }, true, {})
	return true
end

---@param path string
function M.missing(path)
	return M.error(('E447: Can\'t find file "%s" in path'):format(path))
end

---@param path string
---@param position? integer[] Neovim cursor coordinates.
local function open(path, position)
	local absolute = vim.fn.fnamemodify(path, ":p")
	if vim.fn.filereadable(path) == 0 then
		local loaded = false
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			if vim.api.nvim_buf_is_loaded(buf) and vim.api.nvim_buf_get_name(buf) == absolute then
				loaded = true
				break
			end
		end
		if not loaded then
			return M.missing(path)
		end
	end
	if vim.api.nvim_buf_get_name(0) ~= absolute then
		vim.api.nvim_cmd({ cmd = "edit", args = { path }, magic = { file = false } }, {})
	end
	if position then
		vim.api.nvim_win_set_cursor(0, position)
	end
	return true
end

---@param value any
local function positive_integer(value)
	return type(value) == "number" and value > 0 and value < math.huge and value == math.floor(value)
end

---@param name string
---@param result gf.Result
---@return boolean handled
function M.follow(name, result)
	local op = "gf matcher " .. name
	local validate = require("gf.validate")
	if type(result) ~= "table" then
		validate.fail(op, "result", result, "Return {}, {path = ...}, or {url = ...}.")
	end
	if next(result) == nil then
		return false
	end
	if result.url ~= nil then
		validate.options(op, result, { url = true })
		if not validate.text(result.url) then
			validate.fail(op, "url", result.url, "Supply a URL.")
		end
		local process, err = vim.ui.open(result.url)
		if not process then
			return M.error(op .. ": " .. tostring(err))
		end
		return true
	end
	validate.options(op, result, { path = true, line = true, col = true })
	if not validate.text(result.path) then
		validate.fail(op, "path", result.path, "Supply a file path.")
	end
	if result.line ~= nil and not positive_integer(result.line) then
		validate.fail(op, "line", result.line, "Supply a one-based line number.")
	end
	if result.col ~= nil and (not result.line or not positive_integer(result.col)) then
		validate.fail(op, "col", result.col, "Supply a line and a one-based byte column.")
	end
	return open(result.path, result.line and { result.line, (result.col or 1) - 1 })
end

---Select a variable and its literal suffix from a build-file argument.
---@param ctx gf.Context
---@param pattern string Lua pattern capturing the variable
---@return string?, string?
function M.reference(ctx, pattern)
	local line, col = ctx.line_content, ctx.col
	local i = 1
	while i <= #line do
		local c = line:sub(i, i)
		if c == "#" then
			break
		end
		local quoted = c == '"' or c == "'"
		local start = quoted and i + 1 or i
		local a, b, var = line:find(pattern, start)
		local boundary = quoted or i == 1 or line:sub(i - 1, i - 1):match("[%s(=;:]")
		if a == start and boundary then
			local stop = quoted and line:find(c, b + 1, true) or line:find("[%s()#;\"']", b + 1)
			local last = (stop or #line + 1) - 1
			local suffix = line:sub(b + 1, last)
			if col >= start and col <= last and suffix ~= "" and not suffix:find("[$%*%?]") then
				return var, suffix
			end
			i = last + (quoted and 2 or 1)
		elseif quoted then
			i = (line:find(c, start, true) or #line) + 1
		else
			i = i + 1
		end
	end
end

local scripts =
	vim.fs.joinpath(vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)))), "scripts")
---@param name string
---@param data table
---@return table?
function M.adapter(name, data)
	if vim.fn.executable("node") == 0 then
		return
	end
	local result = vim.system(
		{ "node", vim.fs.joinpath(scripts, name .. ".cjs") },
		{ stdin = vim.json.encode(data), text = true }
	):wait()
	if result.code == 0 and result.stdout ~= "" then
		return vim.json.decode(result.stdout)
	end
end

return M
