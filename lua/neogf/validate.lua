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
	error(("neogf.%s: %s = %s. %s"):format(op, field, vim.inspect(value), remedy), 0)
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

return V
