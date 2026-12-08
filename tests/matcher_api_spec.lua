describe("Matcher callbacks", function()
	require("tests.editor")(before_each, after_each)

	local gf, api, register, path, line, col, source, url
	before_each(function()
		gf = require("gf")
		api = vim.api
		function register(fn)
			gf.register_matcher({ name = "fixture", desc = "Resolve test reference", filetypes = { "x" }, match = fn })
		end
		gf.setup()
		vim.bo.filetype = "x"
		vim.bo.bufhidden = "hide"
		path = vim.fn.tempname() .. " [%#].txt"
		vim.fn.writefile({ "one", "éabc" }, path)
		line = 'é "${SRC}/one.h" "${GEN}/${ARCH}/two.h"'
		api.nvim_buf_set_lines(0, 0, -1, false, { line })
		col = line:find("GEN", 1, true)
		api.nvim_win_set_cursor(0, { 1, col - 1 })
		source = api.nvim_get_current_buf()
		url = "https://example.test/a?b=c#d"
	end)
	it("hands a literal directory path to the editor", function()
		local dir = vim.fn.tempname() .. " source tree"
		vim.fn.mkdir(dir)
		local opened
		api.nvim_create_autocmd("BufEnter", {
			once = true,
			callback = function(event)
				opened = vim.api.nvim_buf_get_name(event.buf)
			end,
		})
		register(function()
			return { path = dir }
		end)
		vim.cmd.normal("gf")
		assert(opened and vim.fs.normalize(dir) == vim.fs.normalize(opened))
	end)
	it("retraces positioned same-file jumps with Ctrl-O", function()
		api.nvim_buf_set_name(0, path)
		api.nvim_buf_set_lines(0, 1, -1, false, { "definition" })
		local origin = api.nvim_win_get_cursor(0)
		for _, result in ipairs({
			{ path = path, line = 2, col = 2 },
			{
				path = path,
				locate = function()
					return { line = 2, col = 2 }
				end,
			},
		}) do
			register(function()
				return result
			end)
			vim.cmd.clearjumps()
			vim.cmd.normal("gf")
			assert(vim.deep_equal({ 2, 1 }, api.nvim_win_get_cursor(0)))
			assert(#vim.fn.getjumplist()[1] == 1)
			vim.cmd.normal({ vim.keycode("<C-O>"), bang = true })
			assert(vim.deep_equal(origin, api.nvim_win_get_cursor(0)))
		end
	end)
	it("preserves jump history for stationary and missing destinations", function()
		api.nvim_buf_set_name(0, path)
		local origin = api.nvim_win_get_cursor(0)
		local history = vim.fn.getjumplist()
		for _, result in ipairs({ { path = path, line = 1, col = col }, { path = path .. ".missing" } }) do
			register(function()
				return result
			end)
			vim.cmd.normal("gf")
			assert(vim.deep_equal(origin, api.nvim_win_get_cursor(0)))
			assert(vim.deep_equal(history, vim.fn.getjumplist()))
		end
	end)
	it("opens URLs and reports launch errors", function()
		local opened = {}
		vim.ui.open = function(value)
			table.insert(opened, value)
			return {}
		end
		register(function(ctx)
			assert(ctx.line == 1 and ctx.col == col and ctx.line_content == line)
			return { url = url }
		end)
		gf.gf()
		assert(vim.deep_equal(opened, { url }))
		vim.ui.open = function()
			return nil, "launch failed"
		end
		gf.gf()
		assert(vim.v.errmsg:find("launch failed", 1, true))
	end)
	it("rejects invalid destinations and conflicting locator coordinates", function()
		for _, value in ipairs({
			true,
			false,
			"bad",
			{ line = 2 },
			{ path = path, col = 1 },
			{ path = path, line = 0 },
			{ path = path, url = url },
			{ url = url, other = true },
			{ path = "" },
		}) do
			register(function()
				return value
			end)
			local ok, err = pcall(gf.gf)
			assert(not ok and err:find("fixture", 1, true))
		end
		local function unexpected()
			error("unexpected locator invocation")
		end
		for _, coords in ipairs({ { line = 1 }, { col = 1 }, { line = 1, col = 1 } }) do
			local result = vim.tbl_extend("force", coords, { path = path, locate = unexpected })
			register(function()
				return result
			end)
			local ok, err = pcall(gf.gf)
			assert(not ok and err:find("fixture") and err:find("locate"))
			for key in pairs(coords) do
				assert(err:find(key))
			end
			assert(vim.fn.bufnr(path) == -1)
		end
	end)
	it("handles locator failures and navigates to line and byte column", function()
		local function unexpected()
			error("unexpected locator invocation")
		end
		local nav = require("gf.navigation")
		for _, entry in ipairs({
			{ result = {}, handled = false },
			{ result = { error = "missing pointer" }, handled = true },
		}) do
			assert(nav.follow("fixture", {
				path = path,
				locate = function(buf)
					assert(api.nvim_get_current_buf() == source and api.nvim_buf_is_loaded(buf))
					return entry.result
				end,
			}) == entry.handled)
			assert(api.nvim_get_current_buf() == source)
		end
		assert(vim.v.errmsg == "missing pointer")
		assert(nav.follow("fixture", { path = path .. ".missing", locate = unexpected }))
		assert(vim.v.errmsg:find("E447") and api.nvim_get_current_buf() == source)
		register(function() end)
		assert(not pcall(gf.gf))
		register(function()
			return { path = path, line = 2, col = 3 }
		end)
		gf.gf()
		assert(require("tests.reference").at(path) and vim.deep_equal(api.nvim_win_get_cursor(0), { 2, 2 }))
		vim.bo.filetype = "x"
		register(function()
			return { path = path, line = 1 }
		end)
		gf.gf()
		assert(vim.deep_equal(api.nvim_win_get_cursor(0), { 1, 0 }))
	end)
	it("captures the reference under the cursor and expands variables once", function()
		local m = require("gf.matcher")
		local pattern = '"([^"]+)"'
		assert(m.capture_at(line, col, pattern) == "${GEN}/${ARCH}/two.h")
		assert(m.capture_at(line, #line, pattern) == "${GEN}/${ARCH}/two.h")
		assert(m.capture_at(line, col - 4, pattern) == nil)
		api.nvim_win_set_cursor(0, { 1, col - 5 })
		assert(require("gf.context")():capture(pattern) == nil)
		api.nvim_win_set_cursor(0, { 1, col - 1 })
		local vars = { GEN = "/a%1", ARCH = "${GEN}" }
		local function expand(token)
			return m.expand(token, "%${([%w_]+)}", function(key)
				return vars[key]
			end)
		end
		assert(expand("${GEN}/${GEN}/${ARCH}") == "/a%1//a%1/${GEN}")
		assert(expand("${SRC}/${GEN}") == nil and expand("plain") == nil)
		register(function(ctx)
			local token = ctx:capture(pattern)
			local resolved = token and expand(token)
			return resolved and { path = resolved } or {}
		end)
		vars.GEN = vim.fs.dirname(path)
		vars.ARCH = "nested"
		local target = vars.GEN .. "/nested/two.h"
		vim.fn.mkdir(vim.fs.dirname(target), "p")
		vim.fn.writefile({}, target)
		gf.gf()
		assert(require("tests.reference").at(target))
		api.nvim_set_current_buf(source)
		vars.ARCH = nil
		assert(not pcall(gf.gf)) -- native gf receives the unresolved reference
		assert(api.nvim_get_current_buf() == source)
	end)
end)
