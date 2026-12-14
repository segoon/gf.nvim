local V = {}

---@param value any
---@return boolean
function V.text(value)
	return type(value) == "string" and value:find("%S") ~= nil
end

---@param op string
---@param field string
---@param value any
---@param remedy string
function V.fail(op, field, value, remedy)
	error(("gf.%s: %s = %s. %s"):format(op, field, vim.inspect(value), remedy), 0)
end

---@param op string
---@param opts table
---@param fields table<string,boolean>
function V.options(op, opts, fields)
	if type(opts) ~= "table" then
		V.fail(op, "options", opts, "Pass a table.")
	end
	for key in pairs(opts) do
		if not fields[key] then
			V.fail(op, "field", key, "Use a documented option.")
		end
	end
end

---@param op string
---@param value any
---@return string[]
function V.filetypes(op, value)
	if value == nil then
		return { "*" }
	end
	if type(value) ~= "table" or not vim.islist(value) then
		V.fail(op, "filetypes", value, "Pass a list of filetype names.")
	end
	for _, ft in ipairs(value) do
		if not V.text(ft) then
			V.fail(op, "filetypes", value, "Use nonempty filetype names.")
		end
	end
	return vim.list_slice(value)
end

---@param op string
---@param spec table
---@return gf.Matcher
function V.provider(op, spec)
	if not V.text(spec.desc) then
		V.fail(op, "desc", spec.desc, "Describe what this matcher follows using a nonblank string.")
	end
	if spec.discover ~= nil or spec.resolve ~= nil then
		if type(spec.discover) ~= "function" or type(spec.resolve) ~= "function" then
			V.fail(op, "discover/resolve", spec, "Supply both discovery and resolution callbacks.")
		end
	elseif not V.text(spec.match) and type(spec.match) ~= "function" then
		V.fail(op, "match", spec.match, "Pass a callback or Lua module name.")
	end
	local filetypes = V.filetypes(op, spec.filetypes)
	for _, field in ipairs({ "basenames", "extensions" }) do
		local aliases = spec[field]
		if aliases ~= nil then
			local remedy = "Map each entry to one of this matcher's declared filetypes."
			if type(aliases) ~= "table" then
				V.fail(op, field, aliases, remedy)
			end
			for basename, ft in pairs(aliases) do
				if
					not V.text(basename)
					or basename:find("[/\\]")
					or (field == "extensions" and basename:find(".", 1, true))
					or not V.text(ft)
					or ft == "*"
					or not vim.tbl_contains(filetypes, ft)
				then
					V.fail(op, field, aliases, remedy)
				end
			end
		end
	end
	return {
		desc = spec.desc,
		filetypes = filetypes,
		extensions = vim.deepcopy(spec.extensions),
		basenames = vim.deepcopy(spec.basenames),
		match = spec.match or spec.resolve,
		discover = spec.discover,
		resolve = spec.resolve,
	}
end

return V
