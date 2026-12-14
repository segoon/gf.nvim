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

---@param node TSNode?
---@param buf integer
---@return string?
local function scalar(node, buf)
	node = unwrap(node)
	if not node then
		return
	end
	local kind = node:type()
	if maps[kind] or sequences[kind] then
		return
	end
	local raw = vim.treesitter.get_node_text(node, buf)
	if kind == "string" then
		local ok, value = pcall(vim.json.decode, raw)
		if ok then
			return value
		end
	else
		return require("gf.formats.yaml.scalar")(node, buf, raw)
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

M.scalar, M.lookup, M.unwrap = scalar, lookup, unwrap
M.maps, M.sequences = maps, sequences

---Describe the scalar under the cursor by its mapping keys and one-based sequence indices.
---@class gf.ScalarSelection
---@field root TSNode
---@field path (string|integer)[]
---@field value string
---@field key boolean
---@field tag string?

---@param ctx gf.Context
---@return gf.ScalarSelection? selection
function M.selection(ctx)
	local hit = ctx:parse_treesitter({ lang = { "json", "yaml" } })
	if not hit then
		return
	end
	return M.selection_at(hit.node, ctx.bufnr)
end

---@param node TSNode
---@param buf integer
---@return gf.ScalarSelection?
---@param value? string Pre-decoded scalar text.
function M.selection_at(node, buf, value)
	local path, key, tag = {}, false, nil
	while node do
		if node:has_error() then
			return
		end
		if not value then
			value = scalar(node, buf)
		end
		local parent = node:parent()
		if not parent or node:type() == "document" then
			if value then
				return { root = unwrap(node), path = path, value = value, key = key, tag = tag }
			end
			return
		end
		local field = parent:field("key")[1]
		if field then
			if not value then
				return
			end
			if field == node and #path == 0 then
				key = true
			end
			table.insert(path, 1, scalar(field, buf) or vim.treesitter.get_node_text(field, buf))
		elseif sequences[parent:type()] then
			if not value then
				return
			end
			local index = 0
			for child in parent:iter_children() do
				if child:named() and child:type() ~= "comment" then
					index = index + 1
				end
				if child == node then
					break
				end
			end
			table.insert(path, 1, index)
			if #path == 1 and parent:parent() then
				for sibling in parent:parent():iter_children() do
					if sibling:type() == "tag" then
						tag = vim.treesitter.get_node_text(sibling, buf)
					end
				end
			end
		end
		node = parent
	end
end

---@param node TSNode?
---@param name string
---@param buf integer
---@return TSNode? key
function M.key(node, name, buf)
	node = unwrap(node)
	if node and maps[node:type()] then
		for pair in node:iter_children() do
			local key = pair:field("key")[1]
			if key and scalar(key, buf) == name then
				return unwrap(key)
			end
		end
	end
end

---@param node TSNode?
---@param name string
---@return table
function M.position(node, name)
	if not node then
		return { error = "gf: unresolved " .. name }
	end
	local row, col = node:start()
	return { line = row + 1, col = col + 1 }
end

---@param buf integer
---@param lang string
---@return TSNode?
function M.root(buf, lang)
	local parser = require("gf.parsers").get(buf, lang)
	local parsed = parser and parser:parse()[1]
	local root = parsed and parsed:root()
	if root and not root:has_error() then
		return unwrap(root)
	end
end

---Visit mapping entries without losing the source positions of their values.
---@param node TSNode?
---@param buf integer
---@param visit fun(name:string, value:TSNode)
function M.entries(node, buf, visit)
	node = unwrap(node)
	if not node or not maps[node:type()] then
		return
	end
	for pair in node:iter_children() do
		local key = pair:field("key")[1]
		local value = pair:field("value")[1]
		if key and value then
			visit(scalar(key, buf) or vim.treesitter.get_node_text(key, buf), value)
		end
	end
end

local yaml_scalars = "[(double_quote_scalar) (single_quote_scalar) (block_scalar) (string_scalar)] @scalar"

---@param node TSNode
---@param range gf.Range
---@return {selection:gf.ScalarSelection,range:gf.Range}?
local function selected_scalar(node, range)
	local kind = node:type()
	local quoted = kind == "string" or kind == "double_quote_scalar" or kind == "single_quote_scalar"
	local span = require("gf.candidates").span(node, range.buf, quoted)
	if require("gf.range").intersects(range, span) then
		local s = M.selection_at(node, range.buf)
		if s and s.value ~= "" then
			return { selection = s, range = span }
		end
	end
end

---Collect selections relative to a nested YAML mapping in original buffer coordinates.
---@param mapping TSNode
---@param prefix integer Number of ancestor path components to remove.
---@param range gf.Range
---@return {selection:gf.ScalarSelection,range:gf.Range}[]
function M.mapping_selections(mapping, prefix, range)
	local entries = {}
	local query = vim.treesitter.query.parse("yaml", yaml_scalars)
	for _, node in query:iter_captures(mapping, range.buf, range.start_row, range.end_row + 1) do
		local entry = selected_scalar(node, range)
		if entry then
			local s = entry.selection
			s.root, s.path = mapping, vim.list_slice(s.path, prefix + 1)
			entries[#entries + 1] = entry
		end
	end
	return entries
end

-- Active providers share a request object during one dispatch or viewport scan.
local selections = setmetatable({}, { __mode = "k" })

---@param range gf.Range
---@return {selection:gf.ScalarSelection,range:gf.Range}[]
function M.selections_in(range)
	local tick = vim.api.nvim_buf_get_changedtick(range.buf)
	local prior = selections[range]
	if prior and prior.tick == tick then
		return prior.entries
	end
	local entries = {}
	local function visit(node)
		local entry = selected_scalar(node, range)
		if entry then
			entries[#entries + 1] = entry
		end
	end
	require("gf.candidates").nodes(range, { json = "(string) @scalar", yaml = yaml_scalars }, visit)
	selections[range] = { tick = tick, entries = entries }
	return entries
end

---Enumerate scalar spans using the same decoded path as cursor resolution.
---@param classify fun(s:gf.ScalarSelection, filename:string, buf:integer):gf.Kind?
---@param accepts? fun(filename:string):boolean?
---@return gf.Discover
function M.discover(classify, accepts)
	return function(range)
		local refs = {}
		local filename = vim.api.nvim_buf_get_name(range.buf)
		if filename == "" or (accepts and not accepts(filename)) then
			return refs
		end
		for _, entry in ipairs(M.selections_in(range)) do
			local kind = classify(entry.selection, filename, range.buf)
			if kind then
				refs[#refs + 1] = { kind = kind, range = entry.range }
			end
		end
		return refs
	end
end

return M
