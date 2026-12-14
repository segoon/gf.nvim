local yaml = require("gf.formats.json_yaml")
local arcadia = require("gf.formats.arcadia")
local M = {}

---@class gf.ArcadiaReference: gf.Reference
---@field base string
---@field value string
---@field deferred? gf.DeferredUrl
---@field origin? string Checkout-relative filename required by the format.

---@alias gf.ArcadiaField fun(s:gf.ScalarSelection,buf:integer,filename:string): string?, string?, string?, gf.DeferredUrl?

---@param basename string|fun(filename:string,buf:integer):boolean
---@param field gf.ArcadiaField
---@param valid? fun(base:string,value:string):boolean
---@param selections? fun(range:gf.Range,filename:string):{selection:gf.ScalarSelection,range:gf.Range}[]
---@return gf.Discover
function M.discover(basename, field, valid, selections)
	return function(range)
		local refs = {}
		local filename = vim.fs.normalize(vim.api.nvim_buf_get_name(range.buf), { expand_env = false })
		local accepts = type(basename) == "function" and basename(filename, range.buf)
			or vim.fs.basename(filename) == basename
		if not accepts then
			return refs
		end
		for _, entry in ipairs(selections and selections(range, filename) or yaml.selections_in(range)) do
			local base, value, origin, deferred = field(entry.selection, range.buf, filename)
			if
				base
				and value
				and (not origin or vim.endswith(filename, "/" .. origin))
				and (valid or M.valid)(base, value)
			then
				local link = base == "url" or base == "abc" or deferred ~= nil
				refs[#refs + 1] = {
					kind = link and "link" or "file",
					range = entry.range,
					base = base,
					value = value,
					origin = origin,
					deferred = deferred,
				}
			end
		end
		return refs
	end
end

---@param base string
---@param value string
---@return boolean
function M.valid(base, value)
	if base == "url" then
		return not value:find("${", 1, true) and value:match("^https?://[^/%s?#]+[^%s]*$") ~= nil
	end
	if base == "abc" then
		return value:match("^[%w][%w_%-]*$") ~= nil
	end
	return arcadia.relative(value) and not value:find("[*?%[]")
end

---@param ctx gf.Context
---@param ref gf.ArcadiaReference?
---@return gf.Result
function M.resolve(ctx, ref)
	if not ref or not ctx.filename then
		return {}
	end
	if ref.deferred then
		return ref.deferred
	end
	local base, v = ref.base, ref.value
	if base == "abc" then
		return { url = arcadia.abc(v) }
	end
	if base == "url" then
		return { url = v }
	end
	local root = arcadia.root(ctx.bufnr, ctx.filename)
	if ref.origin and (not root or vim.fs.relpath(root, ctx.filename) ~= ref.origin) then
		return {}
	end
	local dir = root
	if base == "build" then
		dir = (vim.b[ctx.bufnr].gf or {}).build_root
	elseif base == "module" then
		dir = vim.fs.dirname(ctx.filename)
	end
	return dir and { path = vim.fs.joinpath(dir, v) } or {}
end
return M
