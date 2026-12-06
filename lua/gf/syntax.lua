local M = {}

---Parse the cursor byte in the caller's root parser.
---@param ctx gf.Context
---@param parser vim.treesitter.LanguageTree
---@return Range4?
function M.range(ctx, parser)
	if ctx.col > #ctx.line_content then
		return
	end
	local row, col = ctx.line - 1, ctx.col - 1
	local range = { row, col, row, col + 1 }
	parser:parse(range)
	return range
end

---@param tree vim.treesitter.LanguageTree
---@param range Range4
---@return TSNode?
function M.node(tree, range)
	return tree:named_node_for_range(range, { ignore_injections = true })
end

return M
