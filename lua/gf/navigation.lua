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
function M.open(path, position)
	local buf = vim.fn.bufnr(path)
	if (buf < 0 or not vim.api.nvim_buf_is_loaded(buf)) and vim.fn.filereadable(path) == 0 then
		return M.missing(path)
	end
	if vim.api.nvim_buf_get_name(0) ~= path then
		vim.api.nvim_cmd({ cmd = "edit", args = { path }, magic = { file = false } }, {})
	end
	if position then
		vim.api.nvim_win_set_cursor(0, position)
	end
	return true
end

---Select a variable and its literal suffix from a build-file argument.
---@param pattern string Lua pattern capturing the variable
---@return string?, string?
function M.reference(pattern)
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2] + 1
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
