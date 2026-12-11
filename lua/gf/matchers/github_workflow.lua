return {
	desc = "Follow GitHub job dependencies, reusable workflows and local actions",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		local p = s.path
		if s.key or p[1] ~= "jobs" then
			return
		end
		if p[3] == "needs" and (#p == 3 or type(p[4]) == "number") then
			return "tag"
		end
		if p[#p] == "uses" and s.value:match("^%./") then
			return "file"
		end
	end, function(filename)
		return vim.fs.normalize(filename):match("/%.github/workflows/[^/]+%.ya?ml$") ~= nil
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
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
		if #p == 5 and p[3] == "steps" and type(p[4]) == "number" and p[5] == "uses" then
			if v:sub(1, 2) ~= "./" or v:find("${{", 1, true) or v:match("^%./%.github/workflows/[^/]+%.ya?ml$") then
				return {}
			end
			local dir = vim.fs.joinpath(repo, v:sub(3))
			local yml = vim.fs.joinpath(dir, "action.yml")
			local yaml = vim.fs.joinpath(dir, "action.yaml")
			if vim.fn.filereadable(yml) == 0 and vim.fn.filereadable(yaml) == 1 then
				return { path = yaml }
			end
			return { path = yml }
		end
		return {}
	end,
}
