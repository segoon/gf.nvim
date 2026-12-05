local file_relative = {
	CMAKE_CURRENT_LIST_DIR = true,
	CMAKE_CURRENT_FUNCTION_LIST_DIR = true,
	CMAKE_CURRENT_SOURCE_DIR = true,
	CMAKE_CURRENT_BINARY_DIR = true,
	CMAKE_SOURCE_DIR = true,
	CMAKE_BINARY_DIR = true,
	PROJECT_SOURCE_DIR = true,
	PROJECT_BINARY_DIR = true,
}

local script = vim.fs.joinpath(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h"), "cmake/root.cmake")
---@type table<string,string>
local roots = {}

---@return string?
local function installation_root()
	local executable = vim.fn.exepath("cmake")
	if executable == "" then
		return
	end
	if roots[executable] then
		return roots[executable]
	end
	local ok, process = pcall(vim.system, { executable, "-P", script }, { text = true })
	if not ok then
		return
	end
	local result = process:wait()
	if result.code ~= 0 then
		return
	end
	for line in (result.stderr or ""):gmatch("[^\r\n]+") do
		local dir = line:match("^gf%.nvim CMAKE_ROOT=(.+)$")
		if dir and vim.fn.isabsolutepath(dir) == 1 and vim.fn.isdirectory(dir) == 1 then
			roots[executable] = dir
			return dir
		end
	end
end

return {
	desc = "Follow CMake directory variables",
	filetypes = { "cmake" },
	---@param ctx gf.Context
	---@return gf.Result
	match = function(ctx)
		local reference = require("gf.matchers.support.build_reference")
		local var, suffix = reference(ctx, "%${([%w_]+)}/")
		local dir
		if var == "CMAKE_ROOT" then
			dir = installation_root()
		elseif file_relative[var] then
			local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
			if filename ~= "" then
				dir = vim.fs.dirname(filename)
			end
		end
		if dir then
			return { path = vim.fs.joinpath(dir, suffix) }
		end
		return {}
	end,
}
