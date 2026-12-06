-- YAML flow scalars fold a single physical line break to a space.
---@param text string
---@return string
local function fold(text)
	return (
		text:gsub("[ \t]*\n([ \t\n]*)", function(space)
			local breaks = space:gsub("[^\n]", "")
			return breaks == "" and " " or breaks
		end)
	)
end

local yaml_escapes = {
	["0"] = "\0",
	a = "\a",
	b = "\b",
	t = "\t",
	n = "\n",
	v = "\v",
	f = "\f",
	r = "\r",
	e = "\27",
	N = "\194\133",
	["_"] = "\194\160",
	L = "\226\128\168",
	P = "\226\128\169",
}

---@param raw string
---@return string?
local function yaml_quoted(raw)
	local body = raw:sub(2, -2)
	local pieces, start = {}, 1
	while true do
		local escape = body:find("\\", start, true)
		if not escape then
			break
		end
		table.insert(pieces, fold(body:sub(start, escape - 1)))
		local code = body:sub(escape + 1, escape + 1)
		start = escape + 2
		local width = ({ x = 2, u = 4, U = 8 })[code]
		if width then
			local digits = body:sub(start, start + width - 1)
			local value = tonumber(digits, 16)
			if not value or value > 0x10ffff or (value >= 0xd800 and value <= 0xdfff) then
				return
			end
			table.insert(pieces, vim.fn.nr2char(value))
			start = start + width
		elseif code == "\n" then
			start = body:find("[^ \t]", start) or #body + 1
		else
			table.insert(pieces, yaml_escapes[code] or code)
		end
	end
	table.insert(pieces, fold(body:sub(start)))
	return table.concat(pieces)
end

---Decode literal and folded block scalars, preserving more-indented lines.
---@param node TSNode
---@param buf integer
---@param raw string
---@return string
local function block_scalar(node, buf, raw)
	local lines = vim.split(raw, "\n", { plain = true })
	local header = table.remove(lines, 1):match("^[|>][%d+-]*")
	local indent = tonumber(header:match("%d"))
	if indent then
		local row = node:start()
		local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
		indent = indent + #line:match("^ *")
	else
		for _, line in ipairs(lines) do
			if line:find("%S") then
				indent = #line:match("^ *")
				break
			end
		end
	end
	local out = {}
	for i, line in ipairs(lines) do
		lines[i] = line:sub((indent or 0) + 1)
	end
	for i, line in ipairs(lines) do
		if i > 1 then
			local previous = lines[i - 1]
			local separator = "\n"
			if header:sub(1, 1) == ">" and previous:match("^%S") then
				if line:match("^%S") then
					separator = " "
				elseif line == "" and i < #lines then
					separator = ""
				end
			end
			table.insert(out, separator)
		end
		table.insert(out, line)
	end
	local value = table.concat(out)
	if header:find("-", 1, true) then
		return (value:gsub("\n+$", ""))
	end
	if not header:find("+", 1, true) and value ~= "" then
		return (value:gsub("\n*$", "", 1)) .. "\n"
	end
	return value
end

---@param node TSNode
---@param buf integer
---@param raw string
---@return string?
return function(node, buf, raw)
	local kind = node:type()
	if kind == "double_quote_scalar" then
		local ok, value = pcall(vim.json.decode, raw)
		if ok then
			return value
		end
		return yaml_quoted(raw)
	elseif kind == "single_quote_scalar" then
		return fold((raw:sub(2, -2):gsub("''", "'")))
	elseif kind == "block_scalar" then
		return block_scalar(node, buf, raw)
	elseif kind == "string_scalar" then
		return fold(raw)
	end
end
