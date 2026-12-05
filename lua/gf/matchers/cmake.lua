---@param ctx gf.Context
local function match(ctx)
	local reference = require("gf.matchers.support.build_reference")
	local var, suffix = reference(ctx, "%${CMAKE_CURRENT_([A-Z]+)_DIR}/")
	if not var or not vim.tbl_contains({ "LIST", "SOURCE", "BINARY" }, var) then
		return {}
	end
	local dir = (vim.b[ctx.bufnr].gf or {})["cmake_" .. var:lower() .. "_dir"]
	if var == "LIST" and not dir then
		local depth = 0
		for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.bufnr, 0, ctx.line, false)) do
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
	if type(dir) == "string" and vim.startswith(dir, "/") and suffix then
		return { path = vim.fs.joinpath(dir, suffix) }
	end
	return {}
end

return { desc = "Follow CMake directory variables", filetypes = { "cmake" }, match = match }
