describe("Cursor syntax", function()
	require("tests.editor")(before_each, after_each)

	it("acquires parsers on demand and caches injected syntax per dispatch", function()
		local api = vim.api
		local gf = require("gf")
		local work = 0
		local old = vim.treesitter.get_parser
		vim.treesitter.get_parser = function(...)
			work = work + 1
			return old(...)
		end
		local inspect, hit
		local renamed, expected_name
		local function read(ctx)
			assert(ctx:parse_treesitter({ lang = "absent" }) == nil)
			local value = ctx:parse_treesitter({ lang = "lua" })
			assert(value == ctx:parse_treesitter({ lang = { "lua" } }))
			return value
		end
		gf.register_matcher({
			name = "first",
			desc = "Read cursor syntax",
			match = function(ctx)
				assert(ctx.filename == expected_name)
				ctx:capture("(ok)")
				if renamed then
					api.nvim_buf_set_name(ctx.bufnr, renamed)
				end
				if inspect then
					hit = read(ctx)
				end
				return {}
			end,
		})
		gf.register_matcher({
			name = "second",
			desc = "Use syntax or text",
			match = function(ctx)
				assert(ctx.filename == expected_name)
				if inspect then
					assert(hit == read(ctx))
				end
				return { url = "test:done" }
			end,
		})
		vim.ui.open = function()
			return {}
		end
		gf.setup()
		gf.matchers()
		gf._health_snapshot()
		local body = 'local café = "ok"'
		api.nvim_buf_set_lines(0, 0, -1, false, { body })
		api.nvim_win_set_cursor(0, { 1, body:find("ok", 1, true) - 1 })
		renamed = vim.fn.tempname()
		gf.gf()
		expected_name, renamed = renamed, vim.fn.tempname()
		gf.gf()
		expected_name, renamed = renamed, nil
		gf.gf()
		assert(work == 0)
		local context = require("gf.context")
		local ctx = context()
		for _, options in ipairs({
			false,
			{},
			{ lang = {} },
			{ lang = " " },
			{ lang = { [2] = "lua" } },
			{ lang = { 1 } },
		}) do
			local ok, err = pcall(ctx.parse_treesitter, ctx, options or nil)
			assert(not ok and tostring(err):find("lang"), "expected a lang argument error")
		end
		assert(work == 0)
		inspect = true
		vim.bo.filetype = "no_such_gf_parser"
		gf.gf()
		assert(hit == nil and work == 1)
		vim.bo.filetype = "lua"
		gf.gf()
		assert(
			hit and hit.lang == "lua" and hit.text == "ok" and hit.node:type() == "string_content" and work == 2,
			vim.inspect(hit)
		)
		vim.bo.filetype = "markdown"
		api.nvim_buf_set_lines(0, 0, -1, false, { "```lua", "local identifier = 3", "```" })
		api.nvim_win_set_cursor(0, { 2, 7 })
		gf.gf()
		assert(hit and hit.lang == "lua" and hit.text == "identifier", vim.inspect(hit))
		ctx = context()
		local parser = old(0)
		local parse = parser.parse
		local parses = 0
		parser.parse = function(...)
			parses = parses + 1
			return parse(...)
		end
		assert(ctx:parse_treesitter({ lang = "markdown" }).lang == "markdown")
		local injected = ctx:parse_treesitter({ lang = { "markdown", "lua" } })
		assert(injected.lang == "lua" and injected == ctx:parse_treesitter({ lang = { "lua", "markdown" } }))
		assert(parses == 1)
		parser.parse = parse
		local tree = parser:language_for_range({ 1, 7, 1, 8 })
		tree.named_node_for_range = function()
			error("node lookup failed")
		end
		ctx = context()
		local ok, err = pcall(ctx.parse_treesitter, ctx, { lang = "lua" })
		assert(not ok and tostring(err):find("node lookup failed"))
		tree.named_node_for_range = nil
		api.nvim_buf_set_lines(0, 0, -1, false, { "" })
		gf.gf()
		assert(hit == nil)
	end)
end)
