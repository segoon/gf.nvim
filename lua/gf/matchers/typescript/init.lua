local nav = require("gf.navigation")
local script = vim.fs.joinpath(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h"), "typescript.cjs")

---@param ctx gf.Context
return function(ctx)
	local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
	if filename == "" then
		return {}
	end
	local result = nav.adapter(script, {
		filename = filename,
		text = table.concat(vim.api.nvim_buf_get_lines(ctx.bufnr, 0, -1, false), "\n"),
		cursor = { ctx.line, ctx.col - 1 },
		config = (vim.b[ctx.bufnr].gf or {}).typescript_config,
	})
	if not result then
		return {}
	end
	if result.missing then
		error(('E447: Can\'t find file "%s" in path'):format(result.missing), 0)
	end
	return { path = result.path }
end
