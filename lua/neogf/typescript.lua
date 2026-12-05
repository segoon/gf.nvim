local nav = require("neogf.navigation")

---@param ctx neogf.Context
return function(ctx)
	local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
	if filename == "" then
		return false
	end
	local result = nav.adapter("typescript", {
		filename = filename,
		text = table.concat(vim.api.nvim_buf_get_lines(ctx.bufnr, 0, -1, false), "\n"),
		cursor = vim.api.nvim_win_get_cursor(ctx.winid),
		config = (vim.b[ctx.bufnr].neogf or {}).typescript_config,
	})
	if not result then
		return false
	end
	if result.missing then
		return nav.missing(result.missing)
	end
	return nav.open(result.path)
end
