local yaml = require("gf.matchers.arcadia.shared.yaml")

return {
	desc = "Follow code-generation plugins, build includes and child modules",
	filetypes = { "yaml" },
	discover = yaml.discover("codegen-module.yaml", function(s)
		local p = s.path
		if s.key and #p == 1 and s.value:find("/", 1, true) then
			return "root", s.value
		end
		if not s.key and p[1] == "taxi/tplatform/uservices/plugins/ya-make" and #p == 3 and type(p[3]) == "number" then
			if p[2] == "external-includes" then
				return "root", s.value
			end
			if p[2] == "recurse" then
				return "module", s.value
			end
		end
	end),
	resolve = yaml.resolve,
}
