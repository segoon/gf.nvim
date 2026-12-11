local f = require("tests.reference")
describe("GitLab job reuse", function()
	require("tests.editor")(before_each, after_each)
	local source
	before_each(function()
		require("gf").setup()
		source = f.write(
			vim.fn.tempname(),
			".gitlab-ci.yml",
			[[.base:
  variables:
    MODE: fast
job:
  extends: .base
other:
  extends: [.docker, .base]
  variables: !reference [.base, variables, MODE]
  script: [.base, variables, MODE]
include: [external.yml]
external: {extends: .unknown}]]
		)
	end)
	for _, row in ipairs({ 5, 7, 8 }) do
		it("selects the declaration referenced on line " .. row, function()
			f.select(source, row, row == 8 and "MODE" or ".base")
			f.jump(source, row == 8 and 3 or 1, row == 8 and 4 or 0, "<C-]>")
		end)
	end
	it("declines untagged arrays and unresolved external jobs", function()
		f.select(source, 9, "MODE")
		f.declines("gitlab_ci")
		f.select(source, 11, ".unknown")
		f.declines("gitlab_ci")
	end)
end)
