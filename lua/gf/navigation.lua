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

---@param value any
local function positive_integer(value)
	return type(value) == "number" and value > 0 and value < math.huge and value == math.floor(value)
end

---@param op string
---@param result table
---@return integer[]?
local function coordinates(op, result)
	local validate = require("gf.validate")
	if result.line ~= nil and not positive_integer(result.line) then
		validate.fail(op, "line", result.line, "Supply a one-based line number.")
	end
	if result.col ~= nil and (not result.line or not positive_integer(result.col)) then
		validate.fail(op, "col", result.col, "Supply a line and a one-based byte column.")
	end
	return result.line and { result.line, (result.col or 1) - 1 }
end

---@param absolute string Absolute filename to compare literally.
---@return integer?
function M.find_buffer(absolute)
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_get_name(buf) == absolute then
			return buf
		end
	end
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
	if result.resolve_url ~= nil then
		validate.options(op, result, { resolve_url = true })
		if type(result.resolve_url) ~= "function" then
			validate.fail(op, "resolve_url", result.resolve_url, "Supply a URL lookup callback.")
		end
		result.resolve_url(function(url, err)
			if url then
				M.follow(name, { url = url })
			else
				M.error(op .. ": " .. (err or "URL lookup failed"))
			end
		end)
		return true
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
	validate.options(op, result, { path = true, line = true, col = true, locate = true })
	if not validate.text(result.path) then
		validate.fail(op, "path", result.path, "Supply a file path.")
	end
	local locate = result.locate
	if locate ~= nil then
		if type(locate) ~= "function" or result.line ~= nil or result.col ~= nil then
			validate.fail(op, "locate", result, "Supply a callback without top-level line or col.")
		end
	end
	local position = coordinates(op, result)
	local absolute = vim.fn.fnamemodify(result.path, ":p")
	local buf = M.find_buffer(absolute)
	if not (buf and vim.api.nvim_buf_is_loaded(buf)) and vim.fn.filereadable(absolute) == 0 then
		if position or locate or vim.fn.isdirectory(absolute) == 0 then
			return M.missing(result.path)
		end
	end
	if locate then
		buf = buf or vim.fn.bufadd(absolute)
		vim.fn.bufload(buf)
		local found = locate(buf)
		if type(found) ~= "table" then
			validate.fail(op, "locate result", found, "Return {}, a position, or {error = message}.")
		end
		if next(found) == nil then
			return false
		end
		if found.error ~= nil then
			validate.options(op, found, { error = true })
			if not validate.text(found.error) then
				validate.fail(op, "error", found.error, "Supply a message.")
			end
			return M.error(found.error)
		end
		validate.options(op, found, { line = true, col = true })
		if found.line == nil or found.col == nil then
			validate.fail(op, "locate result", found, "Supply both line and col.")
		end
		position = coordinates(op, found)
	end
	if vim.api.nvim_buf_get_name(0) ~= absolute then
		vim.api.nvim_cmd({ cmd = "edit", args = { result.path }, magic = { file = false } }, {})
	elseif position and not vim.deep_equal(position, vim.api.nvim_win_get_cursor(0)) then
		vim.cmd.normal({ "m'", bang = true })
	end
	if position then
		vim.api.nvim_win_set_cursor(0, position)
	end
	return true
end

return M
