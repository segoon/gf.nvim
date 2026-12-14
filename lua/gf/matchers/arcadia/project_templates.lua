local yaml = require("gf.matchers.arcadia.shared.yaml")
local is = require("gf.formats.ayaml").is

return {
	desc = "Follow project template generator and updater directories",
	filetypes = { "yaml" },
	discover = yaml.discover("templates.yaml", function(s)
		if not s.key and (is(s.path, "templates/#/create/path") or is(s.path, "templates/#/update/path")) then
			return "module", s.value, "devtools/ya/handlers/project/templates/templates.yaml"
		end
	end),
	resolve = yaml.resolve,
}
