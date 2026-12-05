local script = vim.fs.joinpath(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h"), "schema_ref/schema.cjs")

---@param buf integer
local function contents(buf)
	return table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
end

---Only reject values whose key can be read unambiguously.
---@param ctx gf.Context
---@return boolean
local function unrelated_value(ctx)
	local syntax = ctx:parse_treesitter()
	if not syntax or (syntax.lang ~= "json" and syntax.lang ~= "yaml") then
		return false
	end
	local node = syntax.node
	while node do
		local parent = node:parent()
		if not parent then
			return false
		end
		local kind = parent:type()
		if kind == "pair" or kind == "block_mapping_pair" or kind == "flow_pair" then
			local key = parent:field("key")[1]
			if parent:has_error() or not key or node ~= parent:field("value")[1] then
				return false
			end
			local raw = vim.treesitter.get_node_text(key, ctx.bufnr)
			if syntax.lang == "json" then
				local ok, decoded = pcall(vim.json.decode, raw)
				return ok and type(decoded) == "string" and decoded ~= "$ref"
			end
			-- Escapes, tags and complex YAML keys need the document parser.
			local simple = raw:match("^([%w_$.-]+)$")
				or raw:match([[^'([%w_$.-]+)'$]])
				or raw:match([[^"([%w_$.-]+)"$]])
			return simple ~= nil and simple ~= "$ref"
		end
		node = parent
	end
	return false
end

---@param ctx gf.Context
local function match(ctx)
	local nav = require("gf.navigation")
	local filename = vim.api.nvim_buf_get_name(ctx.bufnr)
	if filename == "" or unrelated_value(ctx) then
		return {}
	end
	local ft = vim.bo[ctx.bufnr].filetype
	local result = nav.adapter(script, {
		filename = filename,
		text = contents(ctx.bufnr),
		cursor = { ctx.line, ctx.col - 1 },
		format = (ft == "json" or ft == "yaml") and ft or nil,
	})
	if result and result.pointer ~= nil then
		local buf = vim.fn.bufnr(result.path)
		local text
		if buf >= 0 and vim.api.nvim_buf_is_loaded(buf) then
			text = contents(buf)
		elseif vim.fn.filereadable(result.path) == 1 then
			text = table.concat(vim.fn.readfile(result.path), "\n")
		else
			return { path = result.path }
		end
		result = nav.adapter(script, { filename = result.path, pointer = result.pointer, text = text })
	end
	if not result then
		return {}
	end
	if result.unresolved then
		error("gf: unresolved JSON Pointer #" .. result.unresolved, 0)
	end
	return { path = result.path, line = result.position[1], col = result.position[2] + 1 }
end

return {
	desc = "Follow local JSON and YAML schema references",
	filetypes = { "json", "yaml" },
	match = match,
}
