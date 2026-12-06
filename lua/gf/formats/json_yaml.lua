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
	local node, value, path, key, tag = hit.node, nil, {}, false, nil
	while node do
		if node:has_error() then
			return
		end
		if not value then
			value = scalar(node, ctx.bufnr)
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
			table.insert(path, 1, scalar(field, ctx.bufnr) or vim.treesitter.get_node_text(field, ctx.bufnr))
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
						tag = vim.treesitter.get_node_text(sibling, ctx.bufnr)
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
	local parser = vim.treesitter.get_parser(buf, lang, { error = false })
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

return M
