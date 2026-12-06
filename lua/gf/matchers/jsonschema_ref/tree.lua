local M = {}
local tree = require("gf.matchers.support.tree")
local scalar, lookup, unwrap, maps = tree.scalar, tree.lookup, tree.unwrap, tree.maps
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
	if fragment ~= "" and fragment:sub(1, 1) ~= "/" then
		return require("gf.matchers.jsonschema_ref.anchor")(root, fragment, buf)
	end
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
