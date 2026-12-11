-- Top-level pipeline settings cannot declare jobs.
local settings = {
	default = true,
	include = true,
	stages = true,
	variables = true,
	workflow = true,
	spec = true,
	image = true,
	services = true,
	cache = true,
	before_script = true,
	after_script = true,
	types = true,
}
return {
	desc = "Follow GitLab CI job inheritance and tagged references",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		local p = s.path
		if not s.key and not settings[p[1]] and (p[2] == "extends" or s.tag == "!reference") then
			return "tag"
		end
	end, function(filename)
		return vim.fs.basename(filename) == ".gitlab-ci.yml"
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		if not ctx.filename or vim.fs.basename(ctx.filename) ~= ".gitlab-ci.yml" then
			return {}
		end
		local t = require("gf.formats.json_yaml")
		local s = t.selection(ctx)
		if not s or s.key then
			return {}
		end
		local p, buf = s.path, ctx.bufnr
		if type(p[1]) ~= "string" or settings[p[1]] or s.value:find("%$") then
			return {}
		end
		local names = {}
		if p[2] == "extends" and (#p == 2 or (#p == 3 and type(p[3]) == "number")) then
			names = { s.value }
		elseif s.tag == "!reference" and type(p[#p]) == "number" and #p >= 3 then
			local seq = s.root
			for i = 1, #p - 1 do
				local part = p[i]
				seq = t.lookup(seq, type(part) == "number" and tostring(part - 1) or part, buf)
			end
			for i = 1, p[#p] do
				local name = t.scalar(t.lookup(seq, tostring(i - 1), buf), buf)
				if not name then
					return {}
				end
				table.insert(names, name)
			end
		else
			return {}
		end
		if not t.key(s.root, names[1], buf) and t.lookup(s.root, "include", buf) then
			return {}
		end
		return {
			path = ctx.filename,
			locate = function(target)
				local node = s.root
				for i = 1, #names - 1 do
					node = t.lookup(node, names[i], target)
				end
				return t.position(t.key(node, names[#names], target), table.concat(names, "."))
			end,
		}
	end,
}
