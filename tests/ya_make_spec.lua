describe("ya.make navigation", function()
	require("tests.editor")(before_each, after_each)
	local with_parser = vim.treesitter.language.add("yamake") and it or pending
	local gf, tmp, write, edit, compound, start, a, b, select, at
	before_each(function()
		gf = require("gf")
		tmp = vim.fn.tempname()
		function write(path, lines)
			vim.fn.mkdir(vim.fs.dirname(path), "p")
			assert(vim.fn.writefile(lines or {}, path) == 0)
		end

		function edit(path)
			vim.cmd.edit(vim.fn.fnameescape(path))
		end

		compound = "${ARCADIA_ROOT}/${MODDIR}/config file"
		local line = 'FILES("${CURDIR}/other" "' .. compound .. '")'
		start = assert(line:find(compound, 1, true))
		a, b = tmp .. "/a", tmp .. "/b"
		for _, root in ipairs({ a, b }) do
			write(root .. "/.arcadia.root")
			write(root .. "/mod/config file")
			write(root .. "/mod/ya.make", {
				line,
				"FILES(${CURDIR}/config)",
				"FILES(${BINDIR}/generated.h)",
				"FILES(${ARCADIA_BUILD_ROOT}/${MODDIR}/generated.h)",
				"plain",
				"FILES(${MODDIR}/config)",
				"FILES(${UNKNOWN}/file)",
				"FILES('${CURDIR}/config file') # ${CURDIR}/config",
				"${CURDIR}/config",
			})
			write(root .. "/mod/config")
			write(root .. "/mod/plain")
		end
		function select(root, row, col)
			edit(root .. "/mod/ya.make")
			vim.api.nvim_win_set_cursor(0, { row, col or 6 })
		end
		function at(path)
			assert(require("tests.reference").at(path), vim.api.nvim_buf_get_name(0))
		end

		gf.setup()
	end)
	with_parser("opens only individual Staff arguments", function()
		for _, macro in ipairs({ "OWNER", "SUBSCRIBER" }) do
			local line = macro .. '(alice rb:team "bob" g:team) # carol'
			write(a .. "/mod/ya.make", { line })
			select(a, 1, line:find("bob", 1, true) - 1)
			vim.cmd.edit({ bang = true })
			vim.api.nvim_win_set_cursor(0, { 1, line:find("bob", 1, true) - 1 })
			local buf = vim.api.nvim_get_current_buf()
			local refs = gf.matchers().ya_make.discover(require("gf.range").new(buf, 0, 0, 0, #line))
			assert(#refs == 2 and refs[2].kind == "link")
			local opened
			vim.ui.open = function(url)
				opened = url
				return {}
			end
			vim.cmd.normal("gx")
			assert(opened == "https://staff.yandex-team.ru/bob")
		end
	end)
	with_parser("follows plain macro arguments against the owning base", function()
		write(a .. "/lib/ya.make")
		write(a .. "/mod/lib/ya.make")
		write(a .. "/mod/input file.cpp")
		write(a .. "/mod/settings.inc")
		write(a .. "/mod/ya.make", {
			"PEERDIR(skip lib)",
			"RECURSE(lib)",
			'SRCS(GLOBAL "input file.cpp")',
			"INCLUDE(settings.inc)",
			"OTHER(lib)",
		})
		for _, case in ipairs({
			{ 1, 13, "/lib" },
			{ 2, 9, "/mod/lib" },
			{ 3, 14, "/mod/input file.cpp" },
			{
				4,
				10,
				"/mod/settings.inc",
			},
		}) do
			select(a, case[1], case[2])
			gf.gf()
			at(a .. case[3])
		end
		write(a .. "/input file.cpp")
		for _, case in ipairs({ { 3, 6 }, { 5, 7 }, { 3, 14 } }) do
			select(a, case[1], case[2])
			assert(vim.deep_equal(gf.matchers().ya_make.match(require("gf.context")()), {}))
		end
	end)
	with_parser("expands source paths in the current project", function()
		select(a, 2)
		vim.bo.filetype = ""
		gf.gf()
		at(a .. "/mod/config")
		for _, root in ipairs({ a, b }) do
			for col = start - 1, start + #compound - 2 do
				select(root, 1, col)
				gf.gf()
				at(root .. "/mod/config file")
			end
			select(root, 2)
			vim.cmd.normal("gf")
			at(root .. "/mod/config")
		end
	end)
	with_parser("resolves build and module context and declines unsupported syntax", function()
		local build = tmp .. "/build"
		write(build .. "/mod/generated.h")
		local ctx = { build_root = build, relative_base = a }
		for _, row in ipairs({ 3, 4, 6 }) do
			select(a, row)
			vim.b.gf = ctx
			gf.gf()
			at(row == 6 and a .. "/mod/config" or build .. "/mod/generated.h")
		end
		select(a, 3)
		vim.b.gf = nil
		local function declines()
			return vim.deep_equal(require("gf").matchers().ya_make.match(require("gf.context")()), {})
		end
		assert(declines())
		select(a, 7)
		assert(declines())
		select(a, 8, 8)
		gf.gf()
		at(a .. "/mod/config file")
		for _, col in ipairs({ 6, 28, 35 }) do
			select(a, 8, col)
			assert(declines())
		end
		select(a, 9, 0)
		assert(declines())
		write(a .. "/common.inc", { "FILES(${CURDIR}/config)" })
		edit(a .. "/common.inc")
		vim.api.nvim_win_set_cursor(0, { 1, 6 })
		assert(not gf.matchers({ buffer = 0 }).ya_make)
		vim.bo.filetype = "yamake"
		assert(declines())
		ctx.module_dir = a .. "/mod"
		vim.b.gf = ctx
		vim.cmd.normal("gf")
		at(a .. "/mod/config")
	end)
	with_parser("handles missing destinations and preserves the native count when declining", function()
		local later = 0
		gf.register_matcher({
			name = "later",
			desc = "Observe ya.make fallback",
			filetypes = { "yamake" },
			match = function()
				later = later + 1
				return {}
			end,
		})
		select(a, 1, 10)
		vim.bo.filetype = "yamake"
		write(b .. "/mod/other")
		vim.opt.path = { b .. "/mod", a .. "/mod" }
		local cursor = vim.api.nvim_win_get_cursor(0)
		gf.gf()
		at(a .. "/mod/ya.make")
		assert(vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(0)))
		assert(vim.v.errmsg == "E447: Can't find file \"" .. a .. '/mod/other" in path')
		assert(later == 0)
		select(a, 5, 0)
		vim.cmd.normal("2gf")
		at(a .. "/mod/plain")
		assert(later == 1)
	end)
	it("preserves the native count when the yamake parser is missing", function()
		local function declines()
			return vim.deep_equal(require("gf").matchers().ya_make.match(require("gf.context")()), {})
		end
		vim.opt.path = { b .. "/mod", a .. "/mod" }

		select(a, 2, 16)
		local get_parser = vim.treesitter.get_parser
		vim.treesitter.get_parser = function(buf, lang, ...)
			if lang == "yamake" then
				return nil
			end
			return get_parser(buf, lang, ...)
		end
		assert(declines())
		vim.api.nvim_buf_set_lines(0, -1, -1, false, { "OWNER(bob)" })
		local row = vim.api.nvim_buf_line_count(0) - 1
		assert(
			#gf.matchers().ya_make.discover(require("gf.range").new(vim.api.nvim_get_current_buf(), row, 6, row, 9))
				== 0
		)
		vim.api.nvim_buf_set_lines(0, row, -1, false, {})
		vim.bo.modified = false
		vim.opt_local.isfname:remove("/")
		write(b .. "/mod/config")
		vim.cmd.normal("2gf")
		at(a .. "/mod/config")
		vim.treesitter.get_parser = get_parser
	end)
	with_parser("uses explicit scratch context and respects disabled filetypes", function()
		vim.cmd.enew()
		vim.bo.filetype = "yamake"
		vim.b.gf = { module_dir = a .. "/mod" }
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "FILES(${CURDIR}/config)" })
		vim.api.nvim_win_set_cursor(0, { 1, 8 })
		assert(gf.matchers().ya_make.match(require("gf.context")()).path == a .. "/mod/config")
		vim.cmd.enew({ bang = true })

		gf.setup({ filetypes = {} })
		select(a, 2)
		local ok, err = pcall(gf.gf)
		assert(not ok and err:find("E447", 1, true))
		vim.fn.delete(tmp, "rf")
	end)
end)
