local nav = require("neogf.navigation")

---@param buf integer
local function contents(buf)
	return table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
end

---@param ctx neogf.Context
return function(ctx)
	local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
	if filename == "" then
		return false
	end
	local ft = vim.bo[ctx.bufnr].filetype
	local result = nav.adapter("schema", {
		filename = filename,
		text = contents(ctx.bufnr),
		cursor = vim.api.nvim_win_get_cursor(ctx.winid),
		format = (ft == "json" or ft == "yaml") and ft or nil,
	})
	if result and result.pointer ~= nil then
		local buf = vim.fn.bufnr(result.path)
		local text
		if buf >= 0 and vim.api.nvim_buf_is_loaded(buf) then
			text = contents(buf)
		elseif vim.fn.filereadable(result.path) == 1 then
			text = table.concat(vim.fn.readfile(result.path), "\n")
		else
			return nav.missing(result.path)
		end
		result = nav.adapter("schema", { filename = result.path, pointer = result.pointer, text = text })
	end
	if not result then
		return false
	end
	if result.unresolved then
		return nav.error("neogf: unresolved JSON Pointer #" .. result.unresolved)
	end
	return nav.open(result.path, result.position)
end
