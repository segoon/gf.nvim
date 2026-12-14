local yaml = require("gf.matchers.arcadia.shared.yaml")
local is = require("gf.formats.ayaml").is

return {
	desc = "Open the documentation project’s ABC service",
	filetypes = { "yaml" },
	basenames = { [".yfm"] = "yaml" },
	discover = yaml.discover(".yfm", function(s)
		if not s.key and is(s.path, "docs-viewer/abc-slug") then
			return "abc", s.value
		end
	end),
	resolve = yaml.resolve,
}
