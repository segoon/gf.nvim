describe("Typed navigation", function()
	require("tests.editor")(before_each, after_each)
	local api, gf = vim.api, nil
	local function provider(name, kind, callback)
		gf.register_matcher({
			name = name,
			filetypes = { "typed" },
			desc = "Typed fixture",
			discover = function(query)
				return { { kind = kind, range = require("gf.range").new(query.buf, 0, 0, 0, 5) } }
			end,
			resolve = callback,
		})
	end
	before_each(function()
		gf = require("gf")
		gf.setup()
		vim.bo.filetype = "typed"
		api.nvim_buf_set_lines(0, 0, -1, false, { "token", "destination" })
	end)
	it("tries the next same-kind resolver and stops at handled errors", function()
		local visited = {}
		for _, name in ipairs({ "first", "second", "third" }) do
			provider(name, "file", function()
				table.insert(visited, name)
				return name == "second" and { path = vim.fn.tempname() } or {}
			end)
		end
		vim.cmd.normal("gf")
		assert(vim.deep_equal({ "first", "second" }, visited))
		assert(vim.v.errmsg:find("E447", 1, true))
	end)
	it("opens a link with gx and preserves other keys' fallback", function()
		local opened
		vim.ui.open = function(url)
			opened = url
			return {}
		end
		provider("link", "link", function()
			return { url = "https://example.test" }
		end)
		provider("tag", "tag", function()
			error("lower priority kind")
		end)
		vim.cmd.normal("gx")
		assert(vim.deep_equal("https://example.test", opened))
		local calls = 0
		vim.keymap.set("n", "<C-]>", function()
			calls = calls + vim.v.count1
		end)
		local ok, err = pcall(vim.cmd.normal, "2" .. vim.keycode("<C-]>"))
		vim.keymap.del("n", "<C-]>")
		assert(ok, err)
		assert(vim.deep_equal(2, calls))
	end)
	it("restores explicitly displaced mappings and preserves subsequent overrides", function()
		local buf = api.nvim_get_current_buf()
		vim.bo.filetype = "unrelated"
		local calls = 0
		vim.keymap.set("n", "gx", function()
			calls = calls + vim.v.count1
		end, { buffer = buf })
		provider("fixture", "link", function()
			return {}
		end)
		local selector = { buffer = buf, name = "fixture" }
		gf.enable_matcher(selector)
		vim.cmd.normal("3gx")
		assert(vim.deep_equal(3, calls))
		gf.disable_matcher(selector)
		vim.cmd.normal("gx")
		assert(vim.deep_equal(4, calls))
		gf.enable_matcher(selector)
		vim.keymap.set("n", "gx", function()
			calls = 99
		end, { buffer = buf })
		gf.disable_matcher(selector)
		vim.cmd.normal("gx")
		assert(vim.deep_equal(99, calls))
	end)
	it("returns from successive same-file and cross-file tag jumps", function()
		local other = vim.fn.tempname()
		vim.fn.writefile({ "token" }, other)
		local origin = vim.fn.tempname()
		api.nvim_buf_set_name(0, origin)
		vim.o.hidden = true
		local dest = { path = origin, line = 2, col = 2 }
		provider("tag", "tag", function()
			return dest
		end)
		gf.follow("tag")
		assert(vim.deep_equal({ 2, 1 }, api.nvim_win_get_cursor(0)))
		vim.cmd.normal({ vim.keycode("<C-t>"), bang = true })
		assert(vim.deep_equal({ 1, 0 }, api.nvim_win_get_cursor(0)))
		dest = { path = other }
		gf.follow("tag")
		assert(vim.deep_equal(other, api.nvim_buf_get_name(0)))
		vim.cmd.normal({ vim.keycode("<C-t>"), bang = true })
		assert(vim.deep_equal(origin, api.nvim_buf_get_name(0)))
		local stack = vim.fn.gettagstack()
		dest = { path = origin, line = 1, col = 1 }
		gf.follow("tag")
		dest = { path = other .. ".missing" }
		gf.follow("tag")
		assert(vim.deep_equal(stack, vim.fn.gettagstack()))
	end)
end)
