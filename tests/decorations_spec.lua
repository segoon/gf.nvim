describe("Reference decorations", function()
	require("tests.editor")(before_each, after_each)
	local api, gf, buf, ns, calls
	local function marks()
		return api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })
	end
	local function wait_for(fn)
		assert(vim.wait(1000, fn, 10))
	end
	before_each(function()
		api, gf = vim.api, require("gf")
		buf, ns = api.nvim_get_current_buf(), api.nvim_create_namespace("gf.references")
		vim.bo.filetype = "decor"
		api.nvim_buf_set_lines(buf, 0, -1, false, { "first next url" })
		calls = {}
		gf.register_matcher({
			name = "decor",
			desc = "Visible references",
			filetypes = { "decor" },
			discover = function(q)
				calls[#calls + 1] = q
				if q.start_row > 0 then
					return {}
				end
				local range = require("gf.range")
				return {
					{ kind = "link", range = range.new(buf, 0, 11, 0, 14) },
					{ kind = "file", range = range.new(buf, 0, 0, 0, 5) },
					{
						kind = "tag",
						range = range.new(buf, 0, 6, 0, 10),
					},
				}
			end,
			resolve = function()
				return {}
			end,
		})
	end)
	it("validates every style before changing visible highlights", function()
		gf.setup({ style = { all = { highlight = { underdotted = true, sp = "#7aa2f7" } } } })
		wait_for(function()
			return #marks() == 3
		end)
		local prior = marks()
		local group = { name = prior[1][4].hl_group }
		local style = api.nvim_get_hl(0, group)
		assert(style.underdotted and style.sp == 0x7aa2f7)
		for _, opts in ipairs({
			{ highlight = {} },
			{ virtual_text = {} },
			{ references = true },
			{ sign = "·" },
			{ style = { path = {} } },
			{ style = { file = { virtual_text = { text = "a\nb" } } } },
			{ style = { all = { highlight = { bold = true } }, link = { highlight = { unknown = true } } } },
		}) do
			assert(not pcall(gf.setup, opts))
			assert(vim.deep_equal(prior, marks()))
			assert(vim.deep_equal(style, api.nvim_get_hl(0, group)))
		end
	end)
	it("renders per-kind spans and suffixes at exact byte ranges", function()
		gf.setup({ style = { all = { virtual_text = true } } })
		wait_for(function()
			return #marks() == 3
		end)
		local defaults = {}
		for _, m in ipairs(marks()) do
			defaults[m[3]] = m[4].virt_text[1][1]
		end
		assert(vim.deep_equal(defaults, { [5] = " 🗎", [10] = " ⌖", [14] = " ↗" }))
		gf.setup({
			style = {
				all = { highlight = { underdotted = true }, virtual_text = { highlight = { link = "Comment" } } },
				file = { highlight = false, virtual_text = { text = "custom" } },
				tag = { virtual_text = false },
				link = { highlight = { link = "Underlined" }, virtual_text = { highlight = false } },
			},
		})
		wait_for(function()
			return #marks() == 4
		end)
		local m = marks()
		assert(m[1][3] == 5 and m[1][4].virt_text[1][1] == "custom")
		assert(api.nvim_get_hl(0, { name = m[1][4].virt_text[1][2] }).link == "Comment")
		assert(m[2][3] == 6 and m[2][4].end_col == 10)
		assert(api.nvim_get_hl(0, { name = m[2][4].hl_group }).underdotted)
		assert(m[3][3] == 11 and m[3][4].end_col == 14)
		assert(api.nvim_get_hl(0, { name = m[3][4].hl_group }).link == "Underlined")
		assert(vim.deep_equal(m[4][4].virt_text[1], { " ↗" }))
		gf.setup({ style = { all = { virtual_text = { text = "" } } } })
		assert(#marks() == 0)
		local prior = #calls
		api.nvim_exec_autocmds("WinScrolled", {})
		vim.wait(50)
		assert(#calls == prior)
	end)
	it("shares viewport coverage and refreshes edited splits without an idle crawl", function()
		local lines = {}
		for i = 1, 10000 do
			lines[i] = "first next url"
		end
		api.nvim_buf_set_lines(buf, 0, -1, false, lines)
		gf.setup({ style = { all = { highlight = { underline = true } } } })
		wait_for(function()
			return #calls > 0
		end)
		vim.cmd.split()
		api.nvim_win_set_cursor(0, { 9990, 0 })
		vim.cmd.normal({ "zz", bang = true })
		vim.cmd.redraw()
		api.nvim_exec_autocmds("WinScrolled", {})
		wait_for(function()
			return #calls > 1
		end)
		for _, q in ipairs(calls) do
			assert(q.end_row - q.start_row < 100)
		end
		local prior = #calls
		api.nvim_exec_autocmds("WinScrolled", {})
		vim.wait(50)
		assert(vim.deep_equal(prior, #calls))
		api.nvim_buf_set_lines(buf, 9999, 10000, false, { "changed" })
		api.nvim_exec_autocmds("TextChanged", { buffer = buf })
		wait_for(function()
			return #calls >= prior + 2
		end)
		vim.cmd.close()
	end)
end)
