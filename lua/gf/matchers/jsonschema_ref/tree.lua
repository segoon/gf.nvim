local M = {}
local wrappers = {
	stream = true,
	document = true,
	block_node = true,
	flow_node = true,
	plain_scalar = true,
	block_sequence_item = true,
}
local maps = { object = true, block_mapping = true, flow_mapping = true }
local sequences = { array = true, block_sequence = true, flow_sequence = true }

---@param node TSNode?
---@return TSNode?
local function unwrap(node)
	while node and wrappers[node:type()] do
		local child
		for candidate in node:iter_children() do
			if candidate:named() and candidate:type() ~= "comment" then
				child = candidate
			end
		end
		node = child
	end
	return node
end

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

---@param node TSNode?
---@param buf integer
---@return string?
local function scalar(node, buf)
	node = unwrap(node)
	if not node then
		return
	end
	local kind = node:type()
	local raw = vim.treesitter.get_node_text(node, buf)
	if kind == "string" or kind == "double_quote_scalar" then
		local ok, value = pcall(vim.json.decode, raw)
		if ok then
			return value
		end
		if kind == "double_quote_scalar" then
			return yaml_quoted(raw)
		end
	elseif kind == "single_quote_scalar" then
		return fold((raw:sub(2, -2):gsub("''", "'")))
	elseif kind == "block_scalar" then
		return block_scalar(node, buf, raw)
	elseif kind == "string_scalar" then
		return fold(raw)
	end
end

---@param node TSNode?
---@param token string
---@param buf integer
---@return TSNode?
local function lookup(node, token, buf)
	node = unwrap(node)
	if not node then
		return
	end
	if maps[node:type()] then
		for pair in node:iter_children() do
			local key = pair:field("key")[1]
			if key and (scalar(key, buf) or vim.treesitter.get_node_text(key, buf)) == token then
				return pair:field("value")[1]
			end
		end
	elseif sequences[node:type()] and (token == "0" or token:match("^[1-9]%d*$")) then
		local index = 0
		for child in node:iter_children() do
			if child:named() and child:type() ~= "comment" then
				if index == tonumber(token) then
					return child
				end
				index = index + 1
			end
		end
	end
end

---@param node TSNode
---@param buf integer
---@return string? ref
---@return table[]? resources Outer-to-inner resource roots.
function M.reference(node, buf)
	local ref, resources = nil, {}
	while node do
		if node:has_error() then
			return
		end
		local parent = node:parent()
		if not ref and parent and parent:field("value")[1] == node then
			if scalar(parent:field("key")[1], buf) ~= "$ref" then
				return
			end
			ref = scalar(node, buf)
			if not ref then
				return
			end
		end
		if maps[node:type()] then
			local id = scalar(lookup(node, "$id", buf), buf)
			if id then
				table.insert(resources, 1, { id = id, node = node })
			end
		end
		node = parent
	end
	return ref, resources
end

---@param root TSNode
---@param fragment string Decoded URI fragment.
---@param buf integer
---@return table
function M.position(root, fragment, buf)
	local node = root
	if fragment ~= "" then
		for _, part in ipairs(vim.split(fragment:sub(2), "/", { plain = true })) do
			if part:find("~[^01]") or part:sub(-1) == "~" then
				node = nil
				break
			end
			node = lookup(node, (part:gsub("~1", "/"):gsub("~0", "~")), buf)
			if not node then
				break
			end
		end
	end
	node = unwrap(node)
	if not node then
		return { error = "gf: unresolved JSON Pointer #" .. fragment }
	end
	local row, col = node:start()
	return { line = row + 1, col = col + 1 }
end
return M
