---Resolve a local URI reference against an absolute file URI.
---@param base string
---@param ref string
---@return string?
local function resolve(base, ref)
	if ref:match("^[%a][%w+.-]*:") then
		return ref
	end
	if ref:sub(1, 2) == "//" then
		return (base:match("^([%a][%w+.-]*:)") or "file:") .. ref
	end
	base = base:match("^[^#]*")
	if ref == "" then
		return base
	end
	if ref:sub(1, 1) == "#" then
		return base .. ref
	end
	if not base:match("^file:///") then
		return
	end
	if ref:sub(1, 1) == "/" then
		return "file://" .. ref
	end
	return base:match("^(.*/)") .. ref
end

---@param uri string?
---@return string? path
---@return string? fragment
local function destination(uri)
	if not uri or not uri:match("^file:///") then
		return
	end
	local file, hash = uri:match("^([^#]*)#?(.*)$")
	local unescaped = uri:gsub("%%%x%x", "")
	if
		unescaped:find("%", 1, true)
		or uri:lower():find("%%00")
		or file:find("?", 1, true)
		or file:lower():find("%%2f")
	then
		return
	end
	local ok, path = pcall(vim.uri_to_fname, file)
	if not ok then
		return
	end
	local fragment = vim.uri_decode(hash)
	if fragment ~= "" and fragment:sub(1, 1) ~= "/" then
		return
	end
	return vim.fs.normalize(path, { expand_env = false }), fragment
end

return {
	desc = "Follow local JSON and YAML schema references",
	filetypes = { "json", "yaml" },
	---@param ctx gf.Context
	---@return gf.Result
	match = function(ctx)
		local syntax = ctx:parse_treesitter()
		local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
		if filename == "" or not syntax or (syntax.lang ~= "json" and syntax.lang ~= "yaml") then
			return {}
		end
		local tree = require("gf.matchers.jsonschema_ref.tree")
		local ref, resources = tree.reference(syntax.node, ctx.bufnr)
		if not ref then
			return {}
		end
		local base = vim.uri_from_fname(filename)
		local resource
		for _, item in ipairs(resources) do
			base = resolve(base, item.id)
			if not base then
				return {}
			end
			resource = item.node
		end
		local path, fragment = destination(resolve(base, ref))
		if not path then
			return {}
		end
		local local_resource = resource and path == destination(base)
		return {
			path = local_resource and filename or path,
			locate = function(buf)
				if local_resource then
					return tree.position(resource, fragment, buf)
				end
				local lang = buf == ctx.bufnr and syntax.lang or (path:lower():match("%.json$") and "json" or "yaml")
				local ok, parser = pcall(vim.treesitter.get_parser, buf, lang)
				if not ok or not parser then
					return {}
				end
				local parsed = parser:parse()[1]
				if not parsed or parsed:root():has_error() then
					return {}
				end
				return tree.position(parsed:root(), fragment, buf)
			end,
		}
	end,
}
