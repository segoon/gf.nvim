local nav = require("neogf.navigation")

---@param ctx neogf.Context
return function(ctx)
	local _, suffix = nav.reference("%$%((CURDIR)%)/")
	local dir = (vim.b[ctx.bufnr].neogf or {}).make_curdir
	return suffix ~= nil
		and type(dir) == "string"
		and vim.startswith(dir, "/")
		and nav.open(vim.fs.joinpath(dir, suffix))
end
