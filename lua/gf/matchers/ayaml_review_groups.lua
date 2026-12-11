local a = require("gf.formats.ayaml")
local t = require("gf.formats.json_yaml")

return {
	desc = "Follow Arcanum reviewers to local group declarations",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		local field = "arcanum/review/rules/#/reviewers"
		if not s.key and (a.is(s.path, field .. "/name") or a.is(s.path, field .. "/#/name")) then
			return "tag"
		end
	end, function(filename)
		return vim.fs.basename(filename) == "a.yaml"
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		if not ctx.filename or vim.fs.basename(ctx.filename) ~= "a.yaml" then
			return {}
		end
		local s = a.selection(ctx)
		local reviewers = "arcanum/review/rules/#/reviewers"
		if not s or not (a.is(s.path, reviewers .. "/name") or a.is(s.path, reviewers .. "/#/name")) then
			return {}
		end
		local groups = t.unwrap(a.get(s.root, ctx.bufnr, "arcanum", "review", "groups"))
		if not groups or not t.sequences[groups:type()] then
			return {}
		end
		local target
		for group in groups:iter_children() do
			local name = t.lookup(group, "name", ctx.bufnr)
			if t.scalar(name, ctx.bufnr) == s.value then
				if target then
					return {}
				end
				target = t.unwrap(name)
			end
		end
		if not target then
			return {}
		end
		local row, col = target:start()
		return { path = ctx.filename, line = row + 1, col = col + 1 }
	end,
}
