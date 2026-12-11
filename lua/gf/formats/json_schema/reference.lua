local M = {}
local tree = require("gf.formats.json_yaml")
local scalar, lookup, maps = tree.scalar, tree.lookup, tree.maps

---@param node TSNode
---@param buf integer
---@return string? ref
---@return {id:string, node:TSNode}[] resources Outer-to-inner resource roots.
local function read_reference(node, buf)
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
			if not ref or ref == "" then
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

---Resolve a local URI reference against an absolute file URI.
---@param base string
---@param ref string
---@return string?
local function resolve(base, ref)
	if ref:match("^[%a][%w+.-]*:") then
		return ref
	end
	if ref:sub(1, 2) == "//" then
		return (base:match("^([%a][%w+.-]*:)") or "file:") .. ref
	end
	base = base:match("^[^#]*")
	if ref == "" then
		return base
	end
	if ref:sub(1, 1) == "#" then
		return base .. ref
	end
	if not base:match("^file:///") then
		return
	end
	if ref:sub(1, 1) == "/" then
		return "file://" .. ref
	end
	return base:match("^(.*/)") .. ref
end

---@param uri string?
---@return string? path
---@return string? fragment
local function destination(uri)
	if not uri or not uri:match("^file:///") then
		return
	end
	local file, hash = uri:match("^([^#]*)#?(.*)$")
	local unescaped = uri:gsub("%%%x%x", "")
	if
		unescaped:find("%", 1, true)
		or uri:lower():find("%%00")
		or file:find("?", 1, true)
		or file:lower():find("%%2f")
	then
		return
	end
	local path = vim.uri_to_fname(file)
	local fragment = vim.uri_decode(hash)
	if fragment ~= "" and fragment:sub(1, 1) ~= "/" and not fragment:match("^[%a_][%w_.-]*$") then
		return
	end
	return vim.fs.normalize(path, { expand_env = false }), fragment
end

---@param node TSNode
---@param buf integer
---@param filename string
---@return string? path
---@return string? fragment
---@return TSNode? resource
function M.resolve(node, buf, filename)
	local ref, resources = read_reference(node, buf)
	if not ref then
		return
	end
	local base = vim.uri_from_fname(filename)
	local resource
	for _, item in ipairs(resources) do
		base = resolve(base, item.id)
		if not base then
			return
		end
		resource = item.node
	end
	local path, fragment = destination(resolve(base, ref))
	if not path then
		return
	end
	if resource and path == destination(base) then
		return filename, fragment, resource
	end
	return path, fragment
end

---@param root TSNode
---@param fragment string Decoded URI fragment.
---@param buf integer
---@return table
function M.position(root, fragment, buf)
	if fragment ~= "" and fragment:sub(1, 1) ~= "/" then
		return require("gf.formats.json_schema.anchor")(root, fragment, buf)
	end
	return require("gf.formats.json_pointer").position(root, fragment, buf)
end
return M
