local yaml = require("gf.matchers.arcadia.shared.yaml")
local is = require("gf.formats.ayaml").is

return {
	desc = "Follow Compose test recipe source and build inputs",
	filetypes = { "yaml" },
	discover = yaml.discover("recipe-config.yml", function(s)
		if s.key and is(s.path, "context/*/#/*") then
			if vim.startswith(s.value, "arcadia://") then
				return "root", s.value:sub(11)
			end
			if vim.startswith(s.value, "build://") then
				return "build", s.value:sub(9)
			end
		end
	end),
	resolve = yaml.resolve,
}
