local yaml = require("gf.matchers.arcadia.shared.yaml")
local is = require("gf.formats.ayaml").is

return {
	desc = "Follow IDP property schemas and typed project directory defaults",
	filetypes = { "yaml" },
	discover = yaml.discover("idp.yaml", function(s, buf)
		local path = require("gf.formats.idp")(s, "idp.yaml")
		if path then
			return "root", path
		end
		if not s.key and is(s.path, "schema/properties/arcadia_path/default") then
			local format =
				require("gf.formats.ayaml").get(s.root, buf, "schema", "properties", "arcadia_path", "x-format")
			if require("gf.formats.json_yaml").scalar(format, buf) == "arcadia-path" then
				return "root",
					s.value == "/" and "." or s.value:gsub("^/", ""),
					"infra/idp/mobile-packages/mobile-bootstrap/idp.yaml"
			end
		end
	end),
	resolve = yaml.resolve,
}
