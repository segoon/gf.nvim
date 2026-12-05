---@param ctx gf.Context
local function match(ctx)
	local reference = require("gf.matchers.support.build_reference")
	local _, suffix = reference(ctx, "%$%((CURDIR)%)/")
	local dir = (vim.b[ctx.bufnr].gf or {}).make_curdir
	if type(dir) == "string" and vim.startswith(dir, "/") and suffix then
		return { path = vim.fs.joinpath(dir, suffix) }
	end
	return {}
end

return {
	desc = "Follow paths relative to the Make invocation directory",
	filetypes = { "make" },
	match = match,
}
