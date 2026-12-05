local nav = require("neogf.navigation")

---@param ctx neogf.Context
return function(ctx)
	local var, suffix = nav.reference("%${CMAKE_CURRENT_([A-Z]+)_DIR}/")
	if not var or not vim.tbl_contains({ "LIST", "SOURCE", "BINARY" }, var) then
		return false
	end
	local dir = (vim.b[ctx.bufnr].neogf or {})["cmake_" .. var:lower() .. "_dir"]
	if var == "LIST" and not dir then
		local depth = 0
		for _, line in
			ipairs(vim.api.nvim_buf_get_lines(ctx.bufnr, 0, vim.api.nvim_win_get_cursor(ctx.winid)[1], false))
		do
			local cmd = line:lower():match("^%s*([%a_]+)%s*%(")
			if cmd == "function" or cmd == "macro" then
				depth = depth + 1
			elseif cmd == "endfunction" or cmd == "endmacro" then
				depth = math.max(0, depth - 1)
			end
		end
		local file = vim.api.nvim_buf_get_name(ctx.bufnr)
		dir = depth == 0 and file ~= "" and vim.fs.dirname(file)
	end
	return type(dir) == "string" and vim.startswith(dir, "/") and nav.open(vim.fs.joinpath(dir, suffix))
end
