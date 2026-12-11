local f = require("tests.reference")
describe("YAML provider coexistence", function()
	require("tests.editor")(before_each, after_each)
	it("dispatches a workflow reference and a schema pointer in one buffer", function()
		require("gf").setup()
		local path = f.write(
			vim.fn.tempname(),
			".github/workflows/test.yml",
			[[jobs:
  build: {}
  run: {needs: build}
metadata: {$ref: '#/jobs/build'}]]
		)
		f.select(path, 3, "build")
		f.jump(path, 2, 2, "<C-]>")
		f.select(path, 4, "#/jobs")
		f.jump(path, 2, 9)
	end)
end)
