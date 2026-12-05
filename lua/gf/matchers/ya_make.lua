---@param ctx gf.Context
---@return string?
local function reference_at(ctx)
	local ok, parser = pcall(vim.treesitter.get_parser, ctx.bufnr, "yamake")
	if not ok or not parser then
		return
	end
	local row, col = ctx.line - 1, ctx.col - 1
	local range = { row, col, row, col + 1 }
	parser:parse(range)
	local node = parser:named_node_for_range(range, { ignore_injections = true })
	while node and node:type() ~= "parameters" do
		if node:type() == "ERROR" then
			return
		end
		node = node:parent()
	end
	if not node then
		return
	end
	local query = vim.treesitter.query.parse(
		"yamake",
		[[
		[(unquoted_argument) (single_quoted_element) (double_quoted_element)] @argument
	]]
	)
	for _, argument in query:iter_captures(node, ctx.bufnr, row, row + 1) do
		if vim.treesitter.is_in_node_range(argument, row, col) and not argument:has_error() then
			local text = vim.treesitter.get_node_text(argument, ctx.bufnr)
			return text:match("^%${[%u_]+}.*$")
		end
	end
end

local function resolve(reference, filename, ctx)
	local root = ctx.source_root or vim.fs.root(filename, ".arcadia.root")
	local module = ctx.module_dir
	if not module and vim.fs.basename(filename) == "ya.make" then
		module = vim.fs.dirname(filename)
	end
	local moddir = root and module and vim.fs.relpath(root, module)
	local variables = {
		ARCADIA_ROOT = root,
		ARCADIA_BUILD_ROOT = ctx.build_root,
		MODDIR = moddir,
		CURDIR = module,
		BINDIR = ctx.build_root and moddir and vim.fs.joinpath(ctx.build_root, moddir),
	}
	local pattern = "%${([%u_]+)}"
	if reference:gsub(pattern, ""):find("$", 1, true) then
		return
	end
	local path = require("gf.matcher").expand(reference, pattern, function(name)
		return variables[name]
	end)
	if not path then
		return
	end
	if reference:match("^%${MODDIR}") then
		if not ctx.relative_base then
			return
		end
		path = vim.fs.joinpath(ctx.relative_base, path)
	end
	return vim.fs.normalize(path, { expand_env = false })
end

---Follow a ya.make reference in an eligible buffer.
---@param ctx gf.Context
local function match(ctx)
	local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
	local reference = reference_at(ctx)
	if not reference then
		return {}
	end
	local path = resolve(reference, filename, vim.b[ctx.bufnr].gf or {})
	if not path then
		return {}
	end
	return { path = path }
end

return {
	desc = "Follow ya.make directory variables",
	filetypes = { "yamake" },
	basenames = { ["ya.make"] = "yamake" },
	match = match,
}
