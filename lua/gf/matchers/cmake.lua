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

---@param ctx gf.Context
---@return string? variable
---@return string? suffix
local function reference(ctx)
	local syntax = ctx:parse_treesitter()
	if not syntax or syntax.lang ~= "cmake" then
		return
	end
	local node = syntax.node
	while node do
		local kind = node:type()
		if kind == "quoted_argument" or kind == "unquoted_argument" then
			if node:has_error() then
				return
			end
			local text = vim.treesitter.get_node_text(node, ctx.bufnr)
			if kind == "quoted_argument" then
				local row, col, endrow, endcol = node:range()
				if (ctx.line == row + 1 and ctx.col == col + 1) or (ctx.line == endrow + 1 and ctx.col == endcol) then
					return
				end
				text = text:sub(2, -2)
			elseif text:find(";", 1, true) then
				return
			end
			return text:match("^%${([%w_]+)}/([^$*?\r\n]+)$")
		end
		node = node:parent()
	end
end

return {
	desc = "Follow CMake directory variables",
	filetypes = { "cmake" },
	---@param ctx gf.Context
	---@return gf.Result
	match = function(ctx)
		local var, suffix = reference(ctx)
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
