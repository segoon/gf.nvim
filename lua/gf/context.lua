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
---@field filename string? Name of the invoking buffer.
---@field capture fun(self:gf.Context, pattern:string):string?
---@field parse_treesitter fun(self:gf.Context, opts:{lang:string|string[]}):gf.Syntax?

---@param opts {lang:string|string[]}
---@return string[]
local function languages(opts)
	local lang = type(opts) == "table" and opts.lang
	local names = type(lang) == "string" and { lang } or lang
	if type(names) == "table" and vim.islist(names) and #names > 0 then
		for _, name in ipairs(names) do
			if type(name) ~= "string" or not name:find("%S") then
				error("lang requires nonblank grammar names")
			end
		end
		return names
	end
	error("lang requires a grammar name or a nonempty list of names")
end

---@return gf.Context
---@param buf? integer
---@param row? integer
---@param col? integer
---@param line? string
return function(buf, row, col, line)
	buf = buf or vim.api.nvim_get_current_buf()
	local cursor = row and { row + 1, col } or vim.api.nvim_win_get_cursor(0)
	local filename = vim.api.nvim_buf_get_name(buf)
	local attempted, missing_host, inner, range
	local hits = {}
	return {
		filename = filename ~= "" and filename or nil,
		bufnr = buf,
		winid = vim.api.nvim_get_current_win(),
		count = vim.v.count,
		line = cursor[1],
		col = cursor[2] + 1,
		line_content = line or vim.api.nvim_get_current_line(),
		capture = function(ctx, pattern)
			return require("gf.matcher").capture_at(ctx.line_content, ctx.col, pattern)
		end,
		parse_treesitter = function(ctx, opts)
			local names = languages(opts)
			local syntax = require("gf.syntax")
			if not attempted or (missing_host and vim.tbl_contains(names, missing_host)) then
				attempted = true
				local lang = vim.treesitter.language.get_lang(vim.bo[ctx.bufnr].filetype)
				local parser
				if lang and vim.tbl_contains(names, lang) then
					missing_host = nil
					parser = require("gf.parsers").get(ctx.bufnr, lang)
				else
					parser = vim.treesitter.get_parser(ctx.bufnr, nil, { error = false })
					if not parser then
						missing_host = lang
					end
				end
				range = parser and syntax.range(ctx, parser)
				inner = range and parser:language_for_range(range)
			end
			local tree = inner
			while tree do
				if vim.tbl_contains(names, tree:lang()) then
					if hits[tree] == nil then
						local node = syntax.node(tree, range)
						if node then
							local text = vim.treesitter.get_node_text(node, ctx.bufnr)
							hits[tree] = { node = node, text = text, lang = tree:lang() }
						else
							hits[tree] = false
						end
					end
					return hits[tree] or nil
				end
				tree = tree:parent()
			end
		end,
	}
end
