---@class gf.Syntax
---@field node TSNode
---@field text string
---@field lang string

---@class gf.Context
---@field bufnr integer
---@field winid integer
---@field count integer
---@field line integer One-based line number.
---@field col integer One-based byte column.
---@field line_content string
---@field parse_treesitter fun(self:gf.Context):gf.Syntax?

---@param ctx gf.Context
---@return gf.Syntax?
local function syntax(ctx)
	if ctx.col > #ctx.line_content then
		return nil
	end
	local parser = vim.treesitter.get_parser(ctx.bufnr)
	if not parser then
		return nil
	end
	local row, col = ctx.line - 1, ctx.col - 1
	local range = { row, col, row, col + 1 }
	parser:parse(range)
	local lang = parser:language_for_range(range)
	local node = lang:named_node_for_range(range)
	if node then
		return { node = node, text = vim.treesitter.get_node_text(node, ctx.bufnr), lang = lang:lang() }
	end
	return nil
end

---@return gf.Context
return function()
	local cursor = vim.api.nvim_win_get_cursor(0)
	local attempted, hit = false, nil
	return {
		bufnr = vim.api.nvim_get_current_buf(),
		winid = vim.api.nvim_get_current_win(),
		count = vim.v.count,
		line = cursor[1],
		col = cursor[2] + 1,
		line_content = vim.api.nvim_get_current_line(),
		parse_treesitter = function(ctx)
			if not attempted then
				attempted = true
				local ok, result = pcall(syntax, ctx)
				if ok then
					hit = result
				end
			end
			return hit
		end,
	}
end
