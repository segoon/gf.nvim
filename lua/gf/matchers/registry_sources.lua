local a = require("gf.formats.ayaml")
local t = require("gf.formats.json_yaml")

return {
	desc = "Follow Arcadia CI project registry sources to the source tree",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		if not s.key and a.is(s.path, "sources") then
			return "file"
		end
	end, function(filename)
		return vim.fs.normalize(filename):find("/ci/registry/projects/", 1, true) ~= nil
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		local filename = ctx.filename and vim.fs.normalize(ctx.filename, { expand_env = false })
		if not filename or not filename:find("/ci/registry/projects/", 1, true) then
			return {}
		end
		local registry = a.repo_path(ctx, "ci/registry/projects")
		if not registry or not vim.fs.relpath(registry, filename) then
			return {}
		end
		local s = t.selection(ctx)
		if not s or s.key or not a.is(s.path, "sources") then
			return {}
		end
		local relative = s.value == "/" and "." or s.value:gsub("^/", "")
		local path = a.repo_path(ctx, relative)
		return path and { path = path } or {}
	end,
}
