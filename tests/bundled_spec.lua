describe("Bundled navigation", function()
	require("tests.editor")(before_each, after_each)
	local n, root, file, origin, jump, missing, declined
	before_each(function()
		n = require("gf")
		n.setup()
		root = vim.fs.normalize(vim.fn.tempname())
		function file(path, lines)
			path = root .. "/" .. path
			vim.fn.mkdir(vim.fs.dirname(path), "p")
			vim.fn.writefile(lines or {}, path)
			return path
		end
		function origin(path, ft, lines, row, needle, opts)
			vim.cmd.edit(vim.fn.fnameescape(file(path, lines)))
			vim.bo.filetype = ft
			vim.b.gf = opts
			vim.api.nvim_win_set_cursor(0, { row, assert(lines[row]:find(needle, 1, true)) - 1 })
		end
		function jump(path, pos)
			vim.cmd.normal("gf")
			assert(require("tests.reference").at(root .. "/" .. path), vim.api.nvim_buf_get_name(0))
			if pos then
				assert(vim.deep_equal(vim.api.nvim_win_get_cursor(0), pos), vim.inspect(vim.api.nvim_win_get_cursor(0)))
			end
		end
		function missing(needle)
			local buf, pos = vim.api.nvim_get_current_buf(), vim.api.nvim_win_get_cursor(0)
			vim.v.errmsg = ""
			local ok, err = pcall(vim.cmd.normal, "gf")
			local message = ok and vim.v.errmsg or tostring(err)
			assert(message:find(needle, 1, true), message)
			assert(buf == vim.api.nvim_get_current_buf() and vim.deep_equal(pos, vim.api.nvim_win_get_cursor(0)))
		end
		function declined(name)
			assert(vim.deep_equal(n.matchers()[name].match(require("gf.context")()), {}))
		end
	end)
	it("declines an empty quoted schema reference on either delimiter", function()
		for _, quote in ipairs({ '"', "'" }) do
			origin("schema.yaml", "yaml", { "$ref: " .. quote .. quote }, 1, quote)
			for col = 6, 7 do
				vim.api.nvim_win_set_cursor(0, { 1, col })
				declined("jsonschema_ref")
			end
		end
	end)
	it("resolves CMake directory variables from the current file", function()
		file("cm/helper file")
		origin(
			"cm/module.cmake",
			"cmake",
			{ 'include("${UNKNOWN}/a" "${CMAKE_CURRENT_LIST_DIR}/helper file")' },
			1,
			"helper"
		)
		jump("cm/helper file")
		file("cm/target")
		file("cwd/target")
		file("configured/target")
		local previous_cwd = vim.fn.getcwd()
		vim.cmd.lcd(vim.fn.fnameescape(root .. "/cwd"))
		local stale = {
			cmake_list_dir = root .. "/configured",
			cmake_source_dir = root .. "/configured",
			cmake_binary_dir = root .. "/configured",
		}
		for _, var in ipairs({
			"CMAKE_CURRENT_LIST_DIR",
			"CMAKE_CURRENT_FUNCTION_LIST_DIR",
			"CMAKE_CURRENT_SOURCE_DIR",
			"CMAKE_CURRENT_BINARY_DIR",
			"CMAKE_SOURCE_DIR",
			"CMAKE_BINARY_DIR",
			"PROJECT_SOURCE_DIR",
			"PROJECT_BINARY_DIR",
		}) do
			origin("cm/module.cmake", "cmake", { "include(${" .. var .. "}/target)" }, 1, var, stale)
			jump("cm/target")
		end
		for _, scope in ipairs({ "function", "macro" }) do
			origin(
				"cm/module.cmake",
				"cmake",
				{ scope .. "(example)", "include(${CMAKE_CURRENT_LIST_DIR}/target)", "end" .. scope .. "()" },
				2,
				"target",
				stale
			)
			jump("cm/target")
		end
		origin("cm/module.cmake", "cmake", { "include(${CMAKE_CURRENT_LIST_DIR}/absent)" }, 1, "absent")
		missing(root .. "/cm/absent")
		origin("cm/module.cmake", "cmake", { "include(${UNKNOWN}/target)" }, 1, "UNKNOWN")
		declined("cmake")
		vim.cmd.enew()
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "${PROJECT_SOURCE_DIR}/target" })
		declined("cmake")
		vim.cmd("enew!")
		vim.cmd.lcd(vim.fn.fnameescape(previous_cwd))
	end)
	it("opens Make includes relative to the containing file", function()
		file("inc/mk/rules.mk")
		for _, dir in ipairs({ "one", "two" }) do
			file(dir .. "/mk/rules.mk")
			origin(
				"inc/" .. dir .. ".mk",
				"make",
				{ "include $(CURDIR)/mk/rules.mk" },
				1,
				"rules",
				{ make_curdir = root .. "/" .. dir }
			)
			jump("inc/mk/rules.mk")
		end
		origin("inc/m.mk", "make", { "include $(CURDIR)/absent" }, 1, "CURDIR")
		missing(root .. "/inc/absent")
	end)
	it("follows schema pointers across YAML and JSON and rejects invalid references", function()
		local schema =
			{ "id:", "  $id: nested/resource.json", "  a/b:", '    "~x": [zero, one]', '  $ref: "#/a~1b/%7E0x/1"' }
		origin("schema.yaml", "yaml", schema, 5, "a~1b")
		jump("schema.yaml", { 4, 17 })
		file("nested/items.json", { '{"items":[42]}' })
		schema[5] = "  $ref: items.json#/items/0"
		origin("schema.yaml", "yaml", schema, 5, "items")
		jump("nested/items.json", { 1, 10 })
		file("models.yaml", { "items:", "  - first" })
		origin("api.json", "json", { '{"$ref":"models.yaml#/items/0"}' }, 1, "models")
		jump("models.yaml", { 2, 4 })
		for _, ref in ipairs({ "models.yaml#", "models.yaml" }) do
			origin("api.json", "json", { '{"$ref":"' .. ref .. '"}' }, 1, "models")
			jump("models.yaml", { 1, 0 })
		end
		for _, ref in ipairs({ "models.yaml#/absent", "absent.yaml" }) do
			origin("api.json", "json", { '{"$ref":"' .. ref .. '"}' }, 1, "yaml")
			missing("absent")
		end
		for _, line in ipairs({ '{"other":"models.yaml"}', '{"$ref":"https://example.org/models.yaml"}' }) do
			origin("api.json", "json", { line }, 1, "models")
			declined("jsonschema_ref")
		end
		for _, ref in ipairs({ "bad%zz.yaml", "bad%00.yaml", "bad%2fpath.yaml" }) do
			origin("api.json", "json", { '{"$ref":"' .. ref .. '"}' }, 1, "bad")
			declined("jsonschema_ref")
		end
		-- Exercise real cursor nodes whenever the corresponding grammar is installed.
		for _, fixture in ipairs({
			{ "json", '{"nested":{"other":"models.yaml","$ref":"models.yaml#/items/0"}}' },
			{ "yaml", [[nested: {'other': "models.yaml", '$ref': "models.yaml#/items/0"}]] },
		}) do
			local ft, line = unpack(fixture)
			origin("syntax." .. ft, ft, { line }, 1, "models")
			local ctx = require("gf.context")()
			if ctx:parse_treesitter({ lang = ft }) then
				declined("jsonschema_ref")
				origin("syntax." .. ft, ft, { line }, 1, "items")
				jump("models.yaml", { 2, 4 })
			end
			origin("syntax." .. ft, ft, { line }, 1, "items")
			ctx = require("gf.context")()
			ctx.parse_treesitter = function()
				return nil
			end
			local result = n.matchers().jsonschema_ref.match(ctx)
			assert(vim.deep_equal(result, {}))
		end
		for _, line in ipairs({ '{"$ref":42}', '{"$ref":"#/ok", broken}', '{"nested":{"$ref":false}}' }) do
			origin("bad.json", "json", { line }, 1, "$ref")
			declined("jsonschema_ref")
		end
		local escaped = { [[quoted: {"a/b": value}]], [[$ref: "\x23/quoted/a~1b"]] }
		origin("escaped.yaml", "yaml", escaped, 2, "quoted")
		jump("escaped.yaml", { 1, assert(escaped[1]:find("value", 1, true)) - 1 })
		local block = { "value: found", "$ref: >-", "  #/value" }
		origin("block.yaml", "yaml", block, 3, "value")
		jump("block.yaml", { 1, 7 })
		for _, lines in ipairs({
			{ "two words: found", "$ref: '#/two", "  words'" },
			{ "two words: found", "$ref: >2-", "  #/two", "  words" },
		}) do
			origin("multiline.yaml", "yaml", lines, #lines, "words")
			jump("multiline.yaml", { 1, 11 })
		end
		local unicode = [[{"é":{"0":"mapped"},"$ref":"#/%C3%A9/0"}]]
		origin("unicode.json", "json", { unicode }, 1, "C3")
		jump("unicode.json", { 1, assert(unicode:find('"mapped"', 1, true)) - 1 })
	end)
	it("installs source and destination grammars on one keypress", function()
		file("models.yaml", { "items:", "  - first" })
		origin("api.json", "json", { '{"$ref":"models.yaml#/items/0"}' }, 1, "models")
		local add, installed = vim.treesitter.language.add, {}
		vim.treesitter.language.add = function(lang, ...)
			if (lang == "json" or lang == "yaml") and not vim.tbl_contains(installed, lang) then
				return nil, "missing"
			end
			return add(lang, ...)
		end
		vim.api.nvim_create_user_command("TSInstallSync", function(opts)
			table.insert(installed, opts.args)
		end, { nargs = 1 })
		n.setup({ missing_parsers = "lazy_install" })
		local ok, err = pcall(jump, "models.yaml", { 2, 4 })
		vim.treesitter.language.add = add
		vim.api.nvim_del_user_command("TSInstallSync")
		assert(ok, err)
		assert(vim.deep_equal({ "json", "yaml" }, installed))
	end)
	it("declines on missing parsers and preserves the fallback count", function()
		file("models.yaml", { "items:", "  - first" })
		origin("api.json", "json", { '{"$ref":"models.yaml#/items/0"}' }, 1, "models")
		local get_parser = vim.treesitter.get_parser
		vim.treesitter.get_parser = function(buf, lang, ...)
			if lang == "yaml" then
				return nil
			end
			return get_parser(buf, lang, ...)
		end
		local located = n.matchers().jsonschema_ref.match(require("gf.context")())
		assert(not require("gf.navigation").follow("jsonschema_ref", located))
		assert(require("tests.reference").at(root .. "/api.json"))
		vim.treesitter.get_parser = get_parser
		-- A missing source parser lets the next matcher see the original count.
		file("first/token")
		file("second/token")
		origin("fallback.json", "json", { '{"$ref":"token"}' }, 1, "token")
		vim.opt_local.path = { root .. "/first", root .. "/second" }
		local observed
		n.register_matcher({
			name = "after.schema",
			desc = "Observe fallback",
			filetypes = { "json" },
			match = function(ctx)
				observed = ctx.count
				return {}
			end,
		})
		vim.treesitter.get_parser = function()
			return nil
		end
		vim.cmd.normal("2gf")
		vim.treesitter.get_parser = get_parser
		assert(observed == 2 and require("tests.reference").at(root .. "/second/token"))
	end)
	it("supports explicit and extension matchers", function()
		file("models.yaml")
		file("inc/mk/rules.mk")
		origin("view.ts", "typescript", { "models.yaml" }, 1, "models")
		assert(not n.matchers().typescript and vim.fn.maparg("gf", "n") == "")
		n.register_matcher({
			name = "extension.ts",
			desc = "Follow fixture path",
			filetypes = { "typescript" },
			match = function(ctx)
				return { path = root .. "/" .. ctx.line_content }
			end,
		})
		jump("models.yaml")
		origin("inc/custom.txt", "custom", { "include $(CURDIR)/mk/rules.mk" }, 1, "rules")
		n.enable_matcher({ name = "makefile", buffer = 0 })
		declined("makefile")
		vim.treesitter.language.register("make", "custom")
		jump("inc/mk/rules.mk")
	end)
	it("locates pointers in unsaved target buffers", function()
		vim.o.hidden = true
		origin("models.yaml", "yaml", { "items: []" }, 1, "items")
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "items:", "  - unsaved" })
		origin("ref.json", "json", { '{"$ref":"models.yaml#/items/0"}' }, 1, "models")
		jump("models.yaml", { 2, 4 })
	end)
end)
