local c = require("gf.candidates")
local ranges = require("gf.range")
local literals = { PEERDIR = true, RECURSE = true, INCLUDE = true, SRCS = true }

---@class gf.YaMakeReference: gf.Reference
---@field macro string
---@field value string

---@param query gf.Range
---@return gf.YaMakeReference[]
local function discover(query)
	local refs = {}
	c.nodes(
		query,
		{ yamake = "[(unquoted_argument) (single_quoted_element) (double_quoted_element)] @arg" },
		function(node)
			local param = node:parent()
			if param and param:type() == "quoted_argument" then
				param = param:parent()
			end
			if not param or param:type() ~= "parameters" or param:has_error() then
				return
			end
			local call = param:parent()
			if not call or call:type() ~= "macros" then
				return
			end
			local macro = vim.treesitter.get_node_text(call:named_child(0), query.buf)
			local value = vim.treesitter.get_node_text(node, query.buf)
			local variable = value:match("^%${[%u_]+}.*$")
			local literal = literals[macro]
				and value ~= "GLOBAL"
				and value ~= "ADDINCL"
				and value ~= ""
				and not value:find("[$*?%[%]\\:%c]")
				and vim.fn.isabsolutepath(value) == 0
			local span = c.span(node, query.buf, false)
			local staff = (macro == "OWNER" or macro == "SUBSCRIBER") and value:match("^[a-z][a-z0-9-]*$")
			if (staff or variable or literal) and ranges.intersects(query, span) then
				refs[#refs + 1] = { kind = staff and "link" or "file", range = span, macro = macro, value = value }
			end
		end,
		"yamake"
	)
	return refs
end

---@param reference string
---@param filename string?
---@param ctx table
---@return string?
local function resolve(reference, filename, ctx)
	local root = ctx.source_root or (filename and vim.fs.root(filename, ".arcadia.root"))
	local module = ctx.module_dir
	if not module and filename and vim.fs.basename(filename) == "ya.make" then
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

---@param ctx gf.Context
---@param ref? gf.YaMakeReference
---@return gf.Result
local function match(ctx, ref)
	if not ref then
		local row, col = ctx.line - 1, ctx.col - 1
		ref = discover(ranges.new(ctx.bufnr, row, col, row, col + 1))[1]
	end
	if not ref then
		return {}
	end
	if ref.kind == "link" then
		return { url = "https://staff.yandex-team.ru/" .. ref.value }
	end
	local config = vim.b[ctx.bufnr].gf or {}
	local path
	if ref.value:sub(1, 1) == "$" then
		path = resolve(ref.value, ctx.filename, config)
	else
		local dir = config.module_dir or (ctx.filename and vim.fs.dirname(ctx.filename))
		if ref.macro == "PEERDIR" then
			dir = require("gf.formats.arcadia").root(ctx.bufnr, ctx.filename)
		end
		if (ref.macro == "INCLUDE" or ref.macro == "RECURSE") and ctx.filename then
			dir = vim.fs.dirname(ctx.filename)
		end
		path = dir and vim.fs.joinpath(dir, ref.value)
		if ref.macro == "SRCS" and path then
			local root = require("gf.formats.arcadia").root(ctx.bufnr, ctx.filename)
			for _, base in pairs({ root, config.build_root }) do
				local candidate = vim.fs.normalize(vim.fs.joinpath(base, ref.value), { expand_env = false })
				if candidate ~= vim.fs.normalize(path, { expand_env = false }) and vim.uv.fs_stat(candidate) then
					return {}
				end
			end
			local stat = vim.uv.fs_stat(path)
			if not stat or stat.type ~= "file" then
				return {}
			end
		end
	end
	return path and { path = path } or {}
end

return {
	desc = "Follow ya.make macro paths and directory variables",
	filetypes = { "yamake" },
	basenames = { ["ya.make"] = "yamake" },
	discover = discover,
	resolve = match,
}
