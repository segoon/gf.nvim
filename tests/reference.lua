local M = {}

---@param root string
---@param name string
---@param body string
---@return string
function M.write(root, name, body)
	local path = root .. "/" .. name
	vim.fn.mkdir(vim.fs.dirname(path), "p")
	vim.fn.writefile(vim.split(body, "\n", { plain = true }), path)
	return path
end

---@param path string
---@param row integer
---@param needle string
function M.select(path, row, needle)
	vim.cmd.edit(vim.fn.fnameescape(path))
	vim.bo.filetype = path:match("%.json$") and "json" or "yaml"
	local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
	vim.api.nvim_win_set_cursor(0, { row, assert(line:find(needle, 1, true)) - 1 })
end

---@param path string
---@return boolean
function M.at(path)
	local actual = vim.api.nvim_buf_get_name(0)
	return vim.fs.normalize(path) == vim.fs.normalize(actual)
		or (vim.uv.fs_realpath(path) ~= nil and vim.uv.fs_realpath(path) == vim.uv.fs_realpath(actual))
end

---@param path string
---@param row integer?
---@param col integer? Zero-based byte offset.
---@param key? string
function M.jump(path, row, col, key)
	vim.cmd.normal(vim.keycode(key or "gf"))
	assert(M.at(path), vim.api.nvim_buf_get_name(0))
	if row then
		assert(vim.deep_equal({ row, col }, vim.api.nvim_win_get_cursor(0)))
	end
end

---@param name string
function M.declines(name)
	assert(vim.deep_equal({}, require("gf").matchers()[name].match(require("gf.context")())))
end

return M
