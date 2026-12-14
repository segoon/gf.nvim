local yaml = require("gf.matchers.arcadia.shared.yaml")
local is = require("gf.formats.ayaml").is

return {
	desc = "Open Clownductor projects, design reviews and duty services",
	filetypes = { "yaml" },
	discover = yaml.discover("clownductor_service_info.yaml", function(s)
		if s.key then
			return
		end
		local project = is(s.path, "clownductor_project")
			or is(s.path, "service/clownductor_project")
			or is(s.path, "aliases/#/clownductor_project")
		if project and s.value:match("^[%w][%w_%-]*$") then
			return "url",
				"https://uplatform.tplatform.yandex-team.ru/services-catalog/project/" .. s.value .. "/general"
		end
		if is(s.path, "design_review") then
			return "url", s.value
		end
		if is(s.path, "duty/abc_slug") then
			return "abc", s.value
		end
	end),
	resolve = yaml.resolve,
}
