---Find the smallest supported Make construct containing the cursor.
---@param ctx gf.Context
---@return TSNode?
local function context_node(ctx)
	local syntax = ctx:parse_treesitter()
	if not syntax then
		return
	end
	local node = syntax.node
	if syntax.lang ~= "make" then
		local parser = vim.treesitter.get_parser(ctx.bufnr)
		if not parser or parser:lang() ~= "make" then
			return
		end
		local row, col = ctx.line - 1, ctx.col - 1
		node = parser:named_node_for_range({ row, col, row, col + 1 }, { ignore_injections = true })
	end
	while node do
		local kind = node:type()
		if kind == "comment" or kind == "ERROR" then
			return
		end
		local parent = node:parent()
		if not parent then
			return
		end
		if
			kind == "shell_text"
			or parent:type() == "prerequisites"
			or (parent:type() == "list" and parent:parent() and parent:parent():type() == "include_directive")
			or (parent:type() == "variable_assignment" and parent:field("value")[1] == node)
		then
			if not node:has_error() then
				return node
			end
			return
		end
		node = parent
	end
end

---Assignment values and shell text can each contain several words.
---Limit selection to the syntax range on the invoking line.
---@param ctx gf.Context
---@param node TSNode
---@return string?
local function suffix_at(ctx, node)
	local row, col, endrow, endcol = node:range()
	local line = ctx.line_content
	local first = row == ctx.line - 1 and col + 1 or 1
	local last = endrow == ctx.line - 1 and endcol or #line
	local pos = first
	local shell = node:type() == "shell_text"
	local delimiters = shell and "[%s;&|<>]" or "%s"
	while pos <= last do
		local char = line:sub(pos, pos)
		if char == "#" then
			return
		end
		if char:match(delimiters) then
			pos = pos + 1
		else
			local start = pos
			local quote
			while pos <= last do
				char = line:sub(pos, pos)
				if not quote and char:match(delimiters) then
					break
				end
				if char == "\\" and quote ~= "'" then
					pos = pos + 1
				elseif char == quote then
					quote = nil
				elseif not quote and (char == "'" or char == '"') then
					quote = char
				end
				pos = pos + 1
			end
			if ctx.col >= start and ctx.col < pos then
				if quote then
					return
				end
				local stop = math.min(pos - 1, last)
				local opening = line:sub(start, start)
				if opening == '"' or opening == "'" then
					if line:sub(stop, stop) ~= opening then
						return
					end
					start, stop = start + 1, stop - 1
				end
				if ctx.col < start or ctx.col > stop then
					return
				end
				return line:sub(start, stop):match([[^%$%(CURDIR%)/([^$*?"'\]+)$]])
			end
		end
	end
end

return {
	desc = "Follow CURDIR paths beside the containing Makefile",
	filetypes = { "make" },
	---@param ctx gf.Context
	---@return gf.Result
	match = function(ctx)
		local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
		if filename == "" then
			return {}
		end
		local node = context_node(ctx)
		local suffix = node and suffix_at(ctx, node)
		if suffix then
			return { path = vim.fs.joinpath(vim.fs.dirname(filename), suffix) }
		end
		return {}
	end,
}
