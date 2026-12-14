local f = require("tests.reference")
describe("Arcadia registry sources", function()
	require("tests.editor")(before_each, after_each)
	local root
	local entry = "ci/registry/projects/team/build.yaml"
	before_each(function()
		require("gf").setup()
		root = vim.fs.normalize(vim.fn.tempname())
	end)

	it("opens the directory using either checkout root mechanism", function()
		for _, override in ipairs({ true, false }) do
			local value = override and '"/tools/build"' or "tools/build"
			local source = f.write(root, entry, "sources: " .. value)
			f.write(root, "tools/build/ya.make", "")
			f.select(source, 1, "tools")
			if override then
				vim.b.gf = { source_root = root }
			else
				vim.b.gf = nil
				f.write(root, ".arcadia.root", "")
			end
			f.jump(root .. "/tools/build")
		end
	end)

	it("opens named registry sources at any depth and preserves legacy project files", function()
		local target = f.write(root, "target", "")
		f.write(root, ".arcadia.root", "")
		for _, name in ipairs({
			"ci/registry/build.yaml",
			"ci/registry/a/b/build.yaml",
			"ci/registry/projects/build.yml",
		}) do
			local content = vim.endswith(name, ".yaml") and "job: {sources: target}" or "sources: target"
			f.select(f.write(root, name, content), 1, "target")
			f.jump(target)
		end
	end)
	it("opens registry URLs from exact scalar spans", function()
		f.write(root, ".arcadia.root", "")
		local source = f.write(root, entry, 'maintainers: demo\nsandbox-task: {name: "BUILD X"}\nother: {name: nope}')
		local opened
		vim.ui.open = function(url)
			opened = url
			return {}
		end
		for row, case in ipairs({
			{ "demo", "https://abc.yandex-team.ru/services/demo" },
			{ "BUILD X", "https://sandbox.yandex-team.ru/tasks?type=BUILD%20X" },
		}) do
			f.select(source, row, case[1])
			local col = vim.api.nvim_win_get_cursor(0)[2]
			local refs = require("gf")
				.matchers().registry_sources
				.discover(require("gf.range").new(vim.api.nvim_get_current_buf(), row - 1, col, row - 1, col + 1))
			assert(#refs == 1 and refs[1].range.start_col == col and refs[1].range.end_col == col + #case[1])
			vim.cmd.normal("gx")
			assert(opened == case[2])
		end
		f.select(source, 3, "nope")
		f.declines("registry_sources")
	end)
	it("reports the resolved missing target without moving", function()
		local source = f.write(root, entry, "sources: tools/missing")
		f.write(root, ".arcadia.root", "")
		f.select(source, 1, "tools")
		local cursor = vim.api.nvim_win_get_cursor(0)
		vim.cmd.normal("gf")
		assert(f.at(source))
		assert(vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(0)))
		assert(vim.v.errmsg == ('E447: Can\'t find file "%s/tools/missing" in path'):format(root))
	end)

	it("declines lookalikes and unresolved contexts", function()
		local source = f.write(root, entry, "sources: tools/build")
		f.select(source, 1, "tools")
		f.declines("registry_sources")
		f.write(root, ".arcadia.root", "")
		for _, case in ipairs({
			{ "sources: tools/build", "sources" },
			{ "sources: [tools/build]", "tools" },
			{ "sources: ${ROOT}/tools", "tools" },
			{ "sources: ../tools", "tools" },
		}) do
			source = f.write(root, entry, case[1])
			vim.cmd.edit({ bang = true })
			f.select(source, 1, case[2])
			f.declines("registry_sources")
		end
		source = f.write(root, "ci/registry-old/projects/build.yaml", "sources: target")
		f.select(source, 1, "target")
		f.declines("registry_sources")
		f.write(root, "one/target", "")
		local second = f.write(root, "two/target", "")
		vim.opt_local.path = { root .. "/one", root .. "/two" }
		vim.cmd.normal("2gf")
		assert(f.at(second))
	end)
end)
