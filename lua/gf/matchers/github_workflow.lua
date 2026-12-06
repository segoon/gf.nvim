return {
	desc = "Follow GitHub workflow dependencies and reusable workflows",
	filetypes = { "yaml" },
	---@param ctx gf.Context
	---@return gf.Result
	match = function(ctx)
		local repo = ctx.filename
			and vim.fs.normalize(ctx.filename, { expand_env = false }):match("^(.*)/%.github/workflows/[^/]+%.ya?ml$")
		if not repo then
			return {}
		end
		local t = require("gf.formats.json_yaml")
		local s = t.selection(ctx)
		if not s or s.key then
			return {}
		end
		local p, v = s.path, s.value
		if p[1] ~= "jobs" or type(p[2]) ~= "string" then
			return {}
		end
		if p[3] == "needs" and (#p == 3 or (#p == 4 and type(p[4]) == "number")) and v:match("^[%a_][%w_-]*$") then
			return {
				path = ctx.filename,
				locate = function(buf)
					return t.position(t.key(t.lookup(s.root, "jobs", buf), v, buf), v)
				end,
			}
		end
		if #p == 3 and p[3] == "uses" and v:match("^%./%.github/workflows/[^/$@{}]+%.ya?ml$") then
			return { path = vim.fs.joinpath(repo, v:sub(3)) }
		end
		return {}
	end,
}
