local yaml = require("gf.formats.json_yaml")

---@param root TSNode
---@param buf integer
---@return TSNode? mapping
---@return integer prefix_length
local function preset(root, buf)
	local literal = yaml.unwrap(yaml.lookup(root, "ya.preset", buf))
	if literal and literal:type() ~= "null_scalar" then
		return literal, 1
	end
	return yaml.unwrap(require("gf.formats.ayaml").get(root, buf, "ya", "preset")), 2
end

---@param range gf.Range
---@return {selection:gf.ScalarSelection,range:gf.Range}[]
return function(range)
	local buf = range.buf
	local first = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]
	if not first or vim.trim(first) ~= "---" then
		return {}
	end
	local parser = require("gf.parsers").get(buf, "markdown")
	local tree = parser and parser:parse({ 0, 0, 1, 0 })[1]
	local header = tree and tree:root():named_child(0)
	if not header or header:type() ~= "minus_metadata" or header:start() ~= 0 then
		return {}
	end
	local last = header:end_() - 1
	if
		range.start_row >= last
		or last <= 1
		or vim.trim(vim.api.nvim_buf_get_lines(buf, last, last + 1, false)[1] or "") ~= "---"
	then
		return {}
	end
	parser:parse({ 1, 0, last, 0 })
	local child = parser:children().yaml
	if not child then
		return {}
	end
	for _, parsed in pairs(child:trees()) do
		local root = parsed:root()
		if root:start() >= 1 and root:start() < last and not root:has_error() then
			local mapping, prefix = preset(root, buf)
			if mapping and yaml.maps[mapping:type()] then
				return yaml.mapping_selections(mapping, prefix, range)
			end
		end
	end
	return {}
end
