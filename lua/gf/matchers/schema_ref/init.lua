local nav = require("gf.navigation")
local script = vim.fs.joinpath(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h"), "schema.cjs")

---@param buf integer
local function contents(buf)
	return table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
end

---@param ctx gf.Context
return function(ctx)
	local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
	if filename == "" then
		return {}
	end
	local ft = vim.bo[ctx.bufnr].filetype
	local result = nav.adapter(script, {
		filename = filename,
		text = contents(ctx.bufnr),
		cursor = { ctx.line, ctx.col - 1 },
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
			return { path = result.path }
		end
		result = nav.adapter(script, { filename = result.path, pointer = result.pointer, text = text })
	end
	if not result then
		return {}
	end
	if result.unresolved then
		error("gf: unresolved JSON Pointer #" .. result.unresolved, 0)
	end
	return { path = result.path, line = result.position[1], col = result.position[2] + 1 }
end
