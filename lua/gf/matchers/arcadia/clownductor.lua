local yaml = require("gf.matchers.arcadia.shared.yaml")
local db = require("gf.matchers.arcadia.clownductor.databases")
local is = require("gf.formats.ayaml").is

return {
	desc = "Open Clownductor projects, databases, design reviews and duty services",
	filetypes = { "yaml" },
	discover = yaml.discover("clownductor_service_info.yaml", function(s, buf, filename)
		if s.key then
			return
		end
		local service, kind = db.context(s, buf, filename)
		if service and kind then
			if s.path[#s.path] == "uplatform_db_name" then
				return "url",
					("https://idp.yandex-team.ru/applications/techplatform-%s/databases/db/%s?type=%s"):format(
						service,
						s.value,
						kind
					)
			end
			local lookup = db.cluster(service, s.value, kind, vim.fs.dirname(filename))
			if lookup then
				return "lookup", s.value, nil, lookup
			end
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
