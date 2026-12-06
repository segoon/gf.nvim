describe("Matcher activation", function()
	require("tests.editor")(before_each, after_each)

	local n, api, a, b, calls, provider, run, mapping
	before_each(function()
		n = require("gf")
		api = vim.api
		a = api.nvim_get_current_buf()
		b = api.nvim_create_buf(true, false)
		vim.bo[a].filetype = "custom"
		vim.ui.open = function()
			return {}
		end
		calls = {}
		function provider(name, scope, handled)
			n.register_matcher({
				name = name,
				desc = "Exercise " .. name,
				filetypes = scope,
				match = function(ctx)
					assert(ctx.bufnr == api.nvim_get_current_buf() and ctx.winid == api.nvim_get_current_win())
					table.insert(calls, name .. ctx.count)
					return handled and { url = "test:handled" } or {}
				end,
			})
		end
		function run(keys, expected)
			calls = {}
			vim.cmd.normal(keys)
			assert(table.concat(calls, ",") == expected, vim.inspect(calls))
		end
		function mapping(buf)
			for _, map in ipairs(api.nvim_buf_get_keymap(buf, "n")) do
				if map.lhs == "gf" then
					return map
				end
			end
		end
	end)
	it("preserves mapping ownership across setup and validation errors", function()
		provider("specific", { "custom" })
		provider("named", {})
		provider("wild", nil, true)
		n.setup()
		run("3gf", "specific3,wild3")
		assert(mapping(api.nvim_create_buf(false, true)), "new hidden buffer receives wildcard mapping")
		local owned = mapping(a).callback
		n.setup()
		assert(owned == mapping(a).callback)
		provider("specific", { "custom" }, true)
		run("gf", "specific0")
		local invalid = {
			function()
				n.register_matcher({ name = "specific", desc = "Exercise specific", match = 42 })
			end,
			function()
				n.enable_matcher({ name = "named", filetype = "custom", buffer = 0 })
			end,
			function()
				n.enable_matcher({ name = "absent", buffer = 0 })
			end,
			function()
				n.enable_matcher({ name = "named", buffer = -5 })
			end,
			function()
				n.setup({ filetypes = "custom" })
			end,
		}
		for _, attempt in ipairs(invalid) do
			local ok, err = pcall(attempt)
			assert(not ok and err:find("gf%."))
			assert(mapping(a).callback == owned)
			run("gf", "specific0")
		end
	end)
	it("combines buffer scopes and restores displaced mappings", function()
		provider("specific", { "custom" }, true)
		provider("named", {})
		provider("wild", nil, true)
		n.setup()
		n.enable_matcher({ filetype = "late", buffer = 0 })
		provider("late1", { "late" })
		n.enable_matcher({ name = "late1", buffer = a })
		run("gf", "late10,specific0")
		n.disable_matcher({ name = "late1", buffer = a })
		run("gf", "late10,specific0")
		n.enable_matcher({ name = "named", buffer = 0 })
		n.enable_matcher({ name = "named", buffer = 0 })
		run("gf", "named0,late10,specific0")
		vim.bo[a].filetype = "other"
		run("gf", "named0,late10,wild0")
		n.disable_matcher({ name = "named", buffer = 0 })
		n.setup({ filetypes = {} })
		assert(not mapping(b))
		run("gf", "late10,wild0")
		n.disable_matcher({ filetype = "late", buffer = 0 })
		assert(not mapping(a))
		local prior = function()
			table.insert(calls, "prior")
		end
		vim.keymap.set("n", "gf", prior, { buffer = a, expr = false, silent = true, nowait = true, desc = "prior" })
		n.setup()
		run("gf", "prior")
		n.enable_matcher({ name = "wild", buffer = a })
		run("gf", "wild0")
		n.disable_matcher({ name = "wild", buffer = a })
		local restored = mapping(a)
		assert(
			restored.callback == prior and restored.silent == 1 and restored.nowait == 1 and restored.desc == "prior"
		)
		n.enable_matcher({ name = "wild", buffer = a })
		vim.keymap.set("n", "gf", prior, { buffer = a })
		provider("extra", {})
		run("gf", "prior")
	end)
	it("loads explicitly enabled modules", function()
		n.setup()
		api.nvim_set_current_buf(b)
		package.preload["test.provider"] = function()
			return function()
				table.insert(calls, "module")
				return { url = "test:module" }
			end
		end
		n.register_matcher({ name = "module", desc = "Exercise module", filetypes = {}, match = "test.provider" })
		n.enable_matcher({ name = "module", buffer = b })
		assert(not package.loaded["test.provider"])
		run("gf", "module")
		api.nvim_buf_delete(b, { force = true })
	end)
	local with_parser = vim.treesitter.language.add("yamake") and it or pending
	with_parser("navigates ya.make paths from scratch buffers", function()
		n.setup()
		local scratch = api.nvim_create_buf(false, true)
		api.nvim_set_current_buf(scratch)
		n.enable_matcher({ filetype = "yamake", buffer = 0 })
		local root = vim.fn.tempname()
		vim.fn.mkdir(root)
		vim.fn.writefile({}, root .. "/target")
		vim.b.gf = { source_root = root }
		api.nvim_buf_set_lines(0, 0, -1, false, { "FILES(${ARCADIA_ROOT}/target)" })
		api.nvim_win_set_cursor(0, { 1, 6 })
		vim.cmd.normal("gf")
		assert(vim.bo[scratch].filetype == "")
		assert(require("tests.reference").at(root .. "/target"))
		vim.fn.delete(root, "rf")
	end)
	it("reconciles filetype and filename changes", function()
		-- Automatic activation follows the buffer, including buffers loaded after setup.
		n.register_matcher({
			name = "wild",
			desc = "All filetypes",
			match = function()
				return {}
			end,
		})
		n.setup({ filetypes = { "fresh" } })
		local newer = api.nvim_create_buf(true, false)
		api.nvim_set_current_buf(newer)
		vim.bo.filetype = "fresh"
		assert(mapping(newer))
		vim.bo.filetype = "text"
		assert(not mapping(newer))
		n.setup({ filetypes = { "yamake" } })
		api.nvim_buf_set_name(newer, vim.fn.tempname() .. "/ya.make")
		assert(mapping(newer))
		vim.bo.filetype = "yamake"
		api.nvim_buf_set_name(newer, vim.fn.tempname() .. "/common.inc")
		assert(mapping(newer))
		local ok, err = pcall(n.setup, { matchers = {} })
		assert(not ok and err:find("matchers", 1, true))
		assert(mapping(newer))
	end)
end)
