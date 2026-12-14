local a = require("gf.formats.ayaml")
local t = require("gf.formats.json_yaml")

return {
	desc = "Follow Arcadia CI includes and extends fragments",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		if s.key then
			return
		end
		if a.is(s.path, "ci/includes/*") and s.value:match("%.a%.yaml$") then
			return "file"
		end
		local p = s.path
		local field = type(p[#p]) == "number" and p[#p - 1] or p[#p]
		if field == "extends" and s.value:match("^[^#]*#/.+") then
			return "tag"
		end
	end, function(filename)
		return vim.fs.basename(filename) == "a.yaml" or filename:match("%.a%.yaml$") ~= nil
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		local s = a.selection(ctx)
		if not s then
			return {}
		end
		local p = s.path
		local template = vim.fs.basename(ctx.filename) ~= "a.yaml"
		if not template and a.is(p, "ci/includes/*") and s.value:match("%.a%.yaml$") then
			local path = a.repo_path(ctx, s.value)
			return path and { path = path } or {}
		end
		local field = type(p[#p]) == "number" and #p - 1 or #p
		if p[field] ~= "extends" or not (p[1] == "ci" or (template and (p[1] == "jobs" or p[1] == "any"))) then
			return {}
		end
		local alias, fragment = s.value:match("^([^#]*)#/(.+)$")
		if not fragment then
			return {}
		end
		local path = ctx.filename
		if alias ~= "" then
			local include = not template and t.scalar(a.get(s.root, ctx.bufnr, "ci", "includes", alias), ctx.bufnr)
			if not include or not include:match("%.a%.yaml$") then
				return {}
			end
			path = a.repo_path(ctx, include)
		end
		local tokens = vim.split(fragment, "/", { plain = true })
		local key = table.remove(tokens)
		return a.symbol(path, function(root, buf)
			if alias == "" and not template then
				root = a.get(root, buf, "ci", "definitions")
			end
			local parent = t.unwrap(a.get(root, buf, unpack(tokens)))
			if parent and t.sequences[parent:type()] then
				return t.unwrap(t.lookup(parent, key, buf))
			end
			return t.key(parent, key, buf)
		end)
	end,
}
