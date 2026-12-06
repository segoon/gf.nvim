local f = require("tests.reference")
describe("Taskfile navigation", function()
	require("tests.editor")(before_each, after_each)
	local root, source, site
	before_each(function()
		require("gf").setup()
		root = vim.fn.tempname()
		site = f.write(
			root,
			"automation/site.yml",
			[[version: '3'
includes: {again: ../Taskfile.yml}
tasks:
  build: {}]]
		)
		source = f.write(
			root,
			"Taskfile.yml",
			[[version: '3'
includes:
  docs: {taskfile: ./automation/site.yml}
  short: ./automation/site.yml
tasks:
  lint: {}
  run:
    deps: [lint]
    cmds:
      - task: lint
      - task: docs:build
      - task: short:build
      - task: docs:again:lint
      - task: '{{.NAME}}']]
		)
	end)
	for _, row in ipairs({ 8, 10, 11, 12, 3, 4 }) do
		it("follows the literal reference on line " .. row, function()
			if row < 5 then
				f.select(source, row, "site.yml")
				assert(site == require("gf").matchers().taskfile.match(require("gf.context")()).path)
				f.jump(site)
			elseif row <= 10 then
				f.select(source, row, "lint")
				f.jump(source, 6, 2)
			else
				f.select(source, row, "build")
				f.jump(site, 4, 2)
			end
		end)
	end
	it("declines cyclic and templated calls", function()
		for _, row in ipairs({ 13, 14 }) do
			f.select(source, row, row == 13 and "again" or "NAME")
			f.declines("taskfile")
		end
	end)
end)
