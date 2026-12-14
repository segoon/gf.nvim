---Return the Arcadia source path for an IDP property schema reference.
---@param s gf.ScalarSelection
---@param filename string
---@return string?
return function(s, filename)
	local p = s.path
	if
		s.key
		or vim.fs.basename(filename) ~= "idp.yaml"
		or p[1] ~= "schema"
		or p[#p - 2] ~= "properties"
		or p[#p] ~= "$ref"
	then
		return
	end
	local name = s.value:match("^#/infra/idp/refs/([%w_%-]+)$")
	return name and "infra/idp/refs/" .. name .. ".yaml"
end
