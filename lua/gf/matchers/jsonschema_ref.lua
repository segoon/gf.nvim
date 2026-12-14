return {
	desc = "Follow local JSON and YAML schema references",
	filetypes = { "json", "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s, filename)
		if not s.key and s.path[#s.path] == "$ref" and not require("gf.formats.idp")(s, filename) then
			return "file"
		end
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		local syntax = ctx:parse_treesitter({ lang = { "json", "yaml" } })
		local filename = ctx.filename
		if not filename or not syntax then
			return {}
		end
		local reference = require("gf.formats.json_schema.reference")
		local path, fragment, resource = reference.resolve(syntax.node, ctx.bufnr, filename)
		if not path then
			return {}
		end
		return {
			path = path,
			locate = function(buf)
				if resource then
					return reference.position(resource, fragment, buf)
				end
				local lang = buf == ctx.bufnr and syntax.lang or (path:lower():match("%.json$") and "json" or "yaml")
				local parser = require("gf.parsers").get(buf, lang)
				if not parser then
					return {}
				end
				local parsed = parser:parse()[1]
				if not parsed or parsed:root():has_error() then
					return {}
				end
				return reference.position(parsed:root(), fragment, buf)
			end,
		}
	end,
}
