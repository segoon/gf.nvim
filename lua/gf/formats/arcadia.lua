local M = {}

---@param buf integer
---@param filename string?
---@return string?
function M.root(buf, filename)
	return (vim.b[buf].gf or {}).source_root or (filename and vim.fs.root(filename, ".arcadia.root"))
end

---The caller validates or percent-encodes the service component.
---@param component string
---@return string
function M.abc(component)
	return "https://abc.yandex-team.ru/services/" .. component
end

---@param v string
---@return boolean
function M.relative(v)
	return v ~= "" and not v:find("^/") and not v:find("[:\\%c%$~]") and not ("/" .. v .. "/"):find("/../", 1, true)
end

---@param value string
---@return string
function M.component(value)
	return (value:gsub("[^A-Za-z0-9._~-]", function(byte)
		return ("%%%02X"):format(byte:byte())
	end))
end

return M
