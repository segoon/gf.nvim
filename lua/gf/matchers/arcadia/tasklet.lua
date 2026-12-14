local yaml = require("gf.matchers.arcadia.shared.yaml")
local is = require("gf.formats.ayaml").is

return {
	desc = "Follow Tasklet schema paths and service, documentation and support links",
	filetypes = { "yaml" },
	discover = yaml.discover("t.yaml", function(s)
		if s.key then
			return
		end
		if is(s.path, "spec/proto_schema/path") then
			return "root", s.value
		end
		if is(s.path, "meta/service") then
			return "abc", s.value
		end
		if is(s.path, "meta/doc_link/url") or is(s.path, "meta/support_links/#/url") then
			return "url", s.value
		end
	end),
	resolve = yaml.resolve,
}
