local t = require("gf.matchers.support.tree")
local schema_maps = {
	["$defs"] = true,
	definitions = true,
	properties = true,
	patternProperties = true,
	dependentSchemas = true,
	dependencies = true,
}
local schema_lists = { allOf = true, anyOf = true, oneOf = true, prefixItems = true }
local schemas = {
	additionalProperties = true,
	unevaluatedProperties = true,
	propertyNames = true,
	additionalItems = true,
	unevaluatedItems = true,
	contains = true,
	["not"] = true,
	["if"] = true,
	["then"] = true,
	["else"] = true,
	contentSchema = true,
}

---@param root TSNode
---@param name string
---@param buf integer
---@return table
return function(root, name, buf)
	root = t.unwrap(root)
	local hits = {}
	---@param node TSNode
	local function visit(node)
		node = t.unwrap(node)
		if not node or not t.maps[node:type()] then
			return
		end
		if node ~= root and t.scalar(t.lookup(node, "$id", buf), buf) then
			return
		end
		if t.scalar(t.lookup(node, "$anchor", buf), buf) == name then
			table.insert(hits, node)
		end
		t.entries(node, buf, function(keyword, value)
			local child = t.unwrap(value)
			if not child then
				return
			end
			if schema_maps[keyword] then
				t.entries(child, buf, function(_, entry)
					visit(entry)
				end)
			elseif (schema_lists[keyword] or keyword == "items") and t.sequences[child:type()] then
				for item in child:iter_children() do
					if item:named() then
						visit(item)
					end
				end
			elseif schemas[keyword] or keyword == "items" then
				visit(child)
			end
		end)
	end
	visit(root)
	if #hits > 1 then
		return { error = "gf: ambiguous schema anchor #" .. name }
	end
	return t.position(hits[1], "schema anchor #" .. name)
end
