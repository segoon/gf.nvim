---Select a variable and its literal suffix from a build-file argument.
---@param ctx gf.Context
---@param pattern string Lua pattern capturing the variable
---@return string?, string?
return function(ctx, pattern)
	local line, col = ctx.line_content, ctx.col
	local i = 1
	while i <= #line do
		local c = line:sub(i, i)
		if c == "#" then
			break
		end
		local quoted = c == '"' or c == "'"
		local start = quoted and i + 1 or i
		local a, b, var = line:find(pattern, start)
		local boundary = quoted or i == 1 or line:sub(i - 1, i - 1):match("[%s(=;:]")
		if a == start and boundary then
			local stop = quoted and line:find(c, b + 1, true) or line:find("[%s()#;\"']", b + 1)
			local last = (stop or #line + 1) - 1
			local suffix = line:sub(b + 1, last)
			if col >= start and col <= last and suffix ~= "" and not suffix:find("[$%*%?]") then
				return var, suffix
			end
			i = last + (quoted and 2 or 1)
		elseif quoted then
			i = (line:find(c, start, true) or #line) + 1
		else
			i = i + 1
		end
	end
end
