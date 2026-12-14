local yaml = require("gf.formats.json_yaml")
local ayaml = require("gf.formats.ayaml")
local arcadia = require("gf.formats.arcadia")
local ai = require("gf.matchers.arcadia_config.aisuite")
local is = ayaml.is
local templates = "devtools/ya/handlers/project/templates/templates.yaml"
local bootstrap = "infra/idp/mobile-packages/mobile-bootstrap/idp.yaml"
local make_plugin = "taxi/tplatform/uservices/plugins/ya-make"

---@param s gf.ScalarSelection
---@param name string
---@param filename string
---@param buf integer
---@return string? base
---@return string? value
local function field(s, name, filename, buf)
	local p, v = s.path, s.value
	if name == "aisuite.yaml" then
		return ai.field(s, buf)
	elseif name == "recipe-config.yml" then
		if s.key and is(p, "context/*/#/*") then
			if vim.startswith(v, "arcadia://") then
				return "root", v:sub(11)
			end
			if vim.startswith(v, "build://") then
				return "build", v:sub(9)
			end
		end
	elseif name == "codegen-module.yaml" then
		if s.key and #p == 1 and v:find("/", 1, true) then
			return "root", v
		end
		if not s.key and p[1] == make_plugin and #p == 3 and type(p[3]) == "number" then
			if p[2] == "external-includes" then
				return "root", v
			end
			if p[2] == "recurse" then
				return "module", v
			end
		end
	elseif not s.key then
		if name == "t.yaml" then
			if is(p, "spec/proto_schema/path") then
				return "root", v
			end
			if is(p, "meta/service") then
				return "abc", v
			end
			if is(p, "meta/doc_link/url") or is(p, "meta/support_links/#/url") then
				return "url", v
			end
		elseif name == "clownductor_service_info.yaml" then
			if is(p, "design_review") then
				return "url", v
			end
			if is(p, "duty/abc_slug") then
				return "abc", v
			end
		elseif name == ".yfm" and is(p, "docs-viewer/abc-slug") then
			return "abc", v
		elseif
			name == "templates.yaml"
			and vim.endswith(filename, "/" .. templates)
			and (is(p, "templates/#/create/path") or is(p, "templates/#/update/path"))
		then
			return "templates", v
		elseif name == "idp.yaml" then
			local path = require("gf.formats.idp")(s, filename)
			if path then
				return "root", path
			elseif vim.endswith(filename, "/" .. bootstrap) and is(p, "schema/properties/arcadia_path/default") then
				local format = ayaml.get(s.root, buf, "schema", "properties", "arcadia_path", "x-format")
				if yaml.scalar(format, buf) == "arcadia-path" then
					return "bootstrap", v:gsub("^/", "")
				end
			end
		end
	end
end

---@param base string
---@param value string
---@return boolean
local function valid(base, value)
	if base == "url" then
		return not value:find("${", 1, true) and value:match("^https?://[^/%s?#]+[^%s]*$") ~= nil
	end
	if base == "abc" then
		return value:match("^[%w][%w_%-]*$") ~= nil
	end
	if base == "bootstrap" and value == "" then
		return true
	end
	if base == "skillstore" then
		return true
	end
	if base == "preset" or base == "rules" or base == "skills" then
		return ai.valid(value)
	end
	return arcadia.relative(value) and not value:find("[*?%[]")
end

local supported = {}
for _, name in ipairs({
	"t.yaml",
	"templates.yaml",
	"recipe-config.yml",
	"codegen-module.yaml",
	"clownductor_service_info.yaml",
	"aisuite.yaml",
	"idp.yaml",
	".yfm",
}) do
	supported[name] = true
end
---@class gf.ArcadiaReference: gf.Reference
---@field base string
---@field value string

return {
	desc = "Follow verified Arcadia configuration paths and web links",
	filetypes = { "yaml" },
	basenames = { [".yfm"] = "yaml" },
	---@param range gf.Range
	---@return gf.ArcadiaReference[]
	discover = function(range)
		local filename = vim.fs.normalize(vim.api.nvim_buf_get_name(range.buf), { expand_env = false })
		local name = vim.fs.basename(filename)
		local refs = {}
		if not supported[name] then
			return refs
		end
		for _, entry in ipairs(yaml.selections_in(range, name == ".yfm" and "yaml" or nil)) do
			local base, value = field(entry.selection, name, filename, range.buf)
			if base and value and valid(base, value) then
				local link = base == "url" or base == "abc" or base == "skillstore"
				refs[#refs + 1] = { kind = link and "link" or "file", range = entry.range, base = base, value = value }
			end
		end
		return refs
	end,
	---@param ctx gf.Context
	---@param ref gf.ArcadiaReference?
	---@return gf.Result
	resolve = function(ctx, ref)
		if not ref or not ctx.filename then
			return {}
		end
		local base, v = ref.base, ref.value
		if base == "abc" then
			return { url = arcadia.abc(v) }
		end
		if base == "url" then
			return { url = v }
		end
		if base == "skillstore" then
			return { url = "https://skillstore.yandex-team.ru/skills/" .. v }
		end
		local root = arcadia.root(ctx.bufnr, ctx.filename)
		if base == "preset" or base == "rules" or base == "skills" then
			local path = ai.resolve(base, v, root)
			return path and { path = path } or {}
		end
		local dir = root
		if base == "build" then
			dir = (vim.b[ctx.bufnr].gf or {}).build_root
		elseif base == "module" then
			dir = vim.fs.dirname(ctx.filename)
		elseif base == "templates" or base == "bootstrap" then
			local expected = base == "templates" and templates or bootstrap
			if not root or vim.fs.relpath(root, ctx.filename) ~= expected then
				return {}
			end
			if base == "templates" then
				dir = vim.fs.dirname(ctx.filename)
			end
		end
		return dir and { path = vim.fs.joinpath(dir, v) } or {}
	end,
}
