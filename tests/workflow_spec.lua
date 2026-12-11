local f = require("tests.reference")
describe("GitHub workflows", function()
	require("tests.editor")(before_each, after_each)
	local root, source
	before_each(function()
		require("gf").setup()
		root = vim.fs.normalize(vim.fn.tempname())
		source = f.write(
			root,
			".github/workflows/main.yml",
			[[jobs:
  build: {}
  lint: {}
  run:
    needs: build
    uses: ./.github/workflows/test.yml
  release:
    needs: [lint, build]
    steps: [{uses: ./.github/workflows/test.yml}]
  remote: {uses: owner/repo/test.yml@main}
  local_action:
    steps:
      - uses: ./tools/lint
      - uses: ./tools/${{ inputs.action }}
      - uses: owner/action@main]]
		)
	end)
	for _, row in ipairs({ 5, 8 }) do
		it("follows the selected dependency on line " .. row, function()
			f.select(source, row, "build")
			f.jump(source, 2, 2, "<C-]>")
		end)
	end
	it("resolves reusable workflows from the repository root", function()
		local dest = f.write(root, ".github/workflows/test.yml", "jobs: {}")
		f.select(source, 6, "test.yml")
		f.jump(dest)
	end)
	it("resolves step action metadata from the workflow repository", function()
		assert(not vim.fs.relpath(root, vim.fn.getcwd()))
		local yaml = f.write(root, "tools/lint/action.yaml", "name: lint")
		f.select(source, 13, "lint")
		f.jump(yaml)
		local yml = f.write(root, "tools/lint/action.yml", "name: lint")
		f.select(source, 13, "lint")
		f.jump(yml)
	end)
	it("reports missing step metadata at the invoking position", function()
		f.select(source, 13, "lint")
		local pos = vim.api.nvim_win_get_cursor(0)
		vim.cmd.normal("gf")
		assert(vim.v.errmsg:find("E447") and vim.v.errmsg:find(root .. "/tools/lint/action.yml", 1, true))
		assert(require("tests.reference").at(source) and vim.deep_equal(pos, vim.api.nvim_win_get_cursor(0)))
	end)
	it("declines step workflow calls, external references, expressions and unrelated files", function()
		for _, row in ipairs({ 14, 15 }) do
			f.select(source, row, "action")
			f.declines("github_workflow")
		end
		for _, row in ipairs({ 9, 10 }) do
			f.select(source, row, "test.yml")
			f.declines("github_workflow")
		end
		local other = f.write(root, "main.yml", "jobs: {run: {needs: build}}")
		f.select(other, 1, "build")
		f.declines("github_workflow")
	end)
	it("reports the resolved missing workflow", function()
		f.select(source, 6, "test.yml")
		vim.cmd.normal("gf")
		assert(vim.v.errmsg:find("E447", 1, true) and vim.v.errmsg:find(root .. "/.github/workflows/test.yml", 1, true))
	end)
end)
