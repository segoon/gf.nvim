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
			{ "job: {sources: tools/build}", "tools" },
			{ "sources: [tools/build]", "tools" },
			{ "sources: ${ROOT}/tools", "tools" },
			{ "sources: ../tools", "tools" },
		}) do
			source = f.write(root, entry, case[1])
			vim.cmd.edit({ bang = true })
			f.select(source, 1, case[2])
			f.declines("registry_sources")
		end
		source = f.write(root, "ci/registry/projects-old/build.yaml", "sources: target")
		f.select(source, 1, "target")
		f.declines("registry_sources")
		f.write(root, "one/target", "")
		local second = f.write(root, "two/target", "")
		vim.opt_local.path = { root .. "/one", root .. "/two" }
		vim.cmd.normal("2gf")
		assert(f.at(second))
	end)
end)
