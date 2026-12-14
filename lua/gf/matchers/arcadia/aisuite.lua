local yaml = require("gf.matchers.arcadia.shared.yaml")
local ai = require("gf.matchers.arcadia.aisuite.paths")
local arcadia = require("gf.formats.arcadia")
return {
	desc = "Follow AI Suite presets, rules, skills and native hooks",
	filetypes = { "yaml" },
	discover = yaml.discover("aisuite.yaml", ai.field, function(base, value)
		if base == "url" or base == "root" then
			return yaml.valid(base, value)
		end
		return ai.valid(value)
	end),
	---@param ctx gf.Context
	---@param ref gf.ArcadiaReference?
	---@return gf.Result
	resolve = function(ctx, ref)
		if not ref or ref.base == "url" or ref.base == "root" then
			return yaml.resolve(ctx, ref)
		end
		local path = ai.resolve(ref.base, ref.value, arcadia.root(ctx.bufnr, ctx.filename))
		return path and { path = path } or {}
	end,
}
