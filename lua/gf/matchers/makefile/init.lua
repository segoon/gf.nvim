local reference = require("gf.matchers.support.build_reference")

---@param ctx gf.Context
return function(ctx)
	local _, suffix = reference(ctx, "%$%((CURDIR)%)/")
	local dir = (vim.b[ctx.bufnr].gf or {}).make_curdir
	if type(dir) == "string" and vim.startswith(dir, "/") and suffix then
		return { path = vim.fs.joinpath(dir, suffix) }
	end
	return {}
end
