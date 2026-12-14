local f = require("tests.reference")
describe("Arcadia CI navigation", function()
	require("tests.editor")(before_each, after_each)
	local root, source
	before_each(function()
		require("gf").setup()
		root = vim.fs.normalize(vim.fn.tempname())
		f.write(root, ".arcadia.root", "")
	end)

	it("opens registry entries and explicit versions", function()
		source = f.write(
			root,
			"team/a.yaml",
			[[ci:
  flows:
    main:
      jobs:
        build:
          task: common/build.yaml
          version: testing
          input: {task: common/build}
        noop: {task: dummy}
        missing: {task: common/missing}
        remote: {task: common/build, version: live}]]
		)
		local target = f.write(root, "ci/registry/common/build.yaml", "versions:\n  testing: stable")
		f.select(source, 6, "common")
		f.jump(target)
		f.select(source, 7, "testing")
		f.jump(target, 2, 2, "<C-]>")
		f.select(source, 8, "common")
		f.jump(target)
		f.select(source, 9, "dummy")
		f.declines("ayaml_registry")
		f.select(source, 11, "live")
		assert(
			not require("gf.navigation").follow(
				"ayaml_registry",
				require("gf").matchers().ayaml_registry.match(require("gf.context")())
			)
		)
		f.select(source, 10, "common")
		local cursor = vim.api.nvim_win_get_cursor(0)
		vim.cmd.normal("gf")
		assert(vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(0)))
		assert(vim.v.errmsg:find(root .. "/ci/registry/common/missing.yaml", 1, true))
	end)

	it("follows includes and selected tagged fragment entries using live buffers", function()
		source = f.write(
			root,
			"team/a.yaml",
			[[ci:
  includes: {docs: ci/docs.a.yaml, task: ci/docs.a.yaml, service: ci/docs.a.yaml}
  definitions:
    jobs:
      local-job: {}
  flows:
    main:
      jobs:
        build:
          extends: !override
            - "#/jobs/local-job"
            - "docs#/jobs/edited"
            - "unknown#/jobs/nope"]]
		)
		local target = f.write(root, "ci/docs.a.yaml", "jobs:\n  old: {}")
		f.select(source, 2, "ci/docs")
		f.jump(target)
		for _, alias in ipairs({ "task", "service" }) do
			f.select(source, 2, alias .. ": ci/docs")
			local cursor = vim.api.nvim_win_get_cursor(0)
			vim.api.nvim_win_set_cursor(0, { 2, cursor[2] + #alias + 2 })
			f.jump(target)
		end
		vim.api.nvim_buf_set_lines(0, 1, 2, false, { "  edited: {}" })
		f.select(source, 11, "local-job")
		f.jump(source, 5, 6, "<C-]>")
		f.select(source, 12, "edited")
		f.jump(target, 2, 2, "<C-]>")
		f.select(source, 13, "unknown")
		f.declines("ayaml_template")
	end)

	it("uses the buffer source root for template jobs and the template root for local fragments", function()
		source = f.write(
			root,
			"examples/jobs.a.yaml",
			[[jobs:
  run: {task: common/run}
  inherited: {extends: "#/any/variants/0"}
any:
  variants:
    - {title: Testing}]]
		)
		local target = f.write(root, "checkout/ci/registry/common/run.yaml", "versions: {}")
		f.select(source, 2, "common")
		vim.b.gf = { source_root = root .. "/checkout" }
		f.jump(target)
		f.select(source, 3, "variants")
		f.jump(source, 6, 6, "<C-]>")
	end)

	it("resolves graph references within the selected flow and release", function()
		source = f.write(
			root,
			"team/a.yaml",
			[[ci:
  actions: {run: {flow: main}}
  releases:
    app:
      flow: other
      hotfix-flows: [{flow: main}]
      rollback-flows: main
      stages: [{id: stable}]
  diff-actions:
    compare:
      source-job: {action-id: run, job-id: build}
  flows:
    other: {jobs: {build: {}}}
    main:
      jobs:
        build: {}
        check: {needs: build}
        test: {needs: [build], stage: stable }]]
		)
		for _, case in ipairs({
			{ 2, "main", 14, 4 },
			{ 5, "other", 13, 4 },
			{ 6, "main", 14, 4 },
			{ 7, "main", 14, 4 },
			{ 11, "run", 2, 12 },
			{ 11, "build", 16, 8 },
			{ 17, "build", 16, 8 },
			{ 18, "build", 16, 8 },
			{ 18, "stable", 8, 20 },
		}) do
			f.select(source, case[1], case[2])
			f.jump(source, case[3], case[4], "<C-]>")
		end
		vim.api.nvim_buf_set_lines(0, 3, 3, false, { "    extra: {flow: main, stages: [{id: stable}]}" })
		vim.api.nvim_win_set_cursor(0, { 19, assert(vim.fn.getline(19):find("stable", 1, true)) - 1 })
		f.declines("ayaml_graph")
		for _, dir in ipairs({ "first", "second" }) do
			f.write(root, dir .. "/stable", "")
		end
		vim.bo.path = root .. "/first," .. root .. "/second"
		vim.cmd.normal("2gf")
		assert(f.at(root .. "/second/stable"))
	end)
end)
