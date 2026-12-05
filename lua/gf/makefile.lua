local nav = require("gf.navigation")

---@param ctx gf.Context
return function(ctx)
	local _, suffix = nav.reference("%$%((CURDIR)%)/")
	local dir = (vim.b[ctx.bufnr].gf or {}).make_curdir
	return suffix ~= nil
		and type(dir) == "string"
		and vim.startswith(dir, "/")
		and nav.open(vim.fs.joinpath(dir, suffix))
end
