local yaml = require("gf.matchers.arcadia.shared.yaml")
local ai = require("gf.matchers.arcadia.aisuite.paths")
local arcadia = require("gf.formats.arcadia")
---@param filename string
---@param buf integer
---@return boolean
local function accepts(filename, buf)
	local name = vim.fs.basename(filename)
	if name == "aisuite.yaml" then
		return true
	end
	local markdown = name:match("%.mdc?$") ~= nil
	if name == "a.yaml" or not (markdown or vim.endswith(name, ".yaml")) then
		return false
	end
	local root = arcadia.root(buf, filename)
	local path = root and vim.fs.relpath(root, filename)
	if not path then
		return false
	end
	if markdown then
		return not (vim.startswith(path, "ai/artifacts/commands/") or vim.startswith(path, "ai/artifacts/agents/"))
	end
	return vim.startswith(path, "ai/artifacts/presets/")
end

return {
	desc = "Follow AI Suite presets, rules, skills and native hooks",
	filetypes = { "yaml", "markdown", "mdc" },
	extensions = { mdc = "mdc" },
	discover = yaml.discover(accepts, ai.field, function(base, value)
		if base == "url" or base == "root" then
			return yaml.valid(base, value)
		end
		return ai.valid(value)
	end, function(range, filename)
		if vim.endswith(filename, ".yaml") then
			return require("gf.formats.json_yaml").selections_in(range)
		end
		return require("gf.matchers.arcadia.aisuite.frontmatter")(range)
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
