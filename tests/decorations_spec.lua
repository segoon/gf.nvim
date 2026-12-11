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
		api.nvim_buf_set_lines(buf, 0, -1, false, { "first next" })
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
	it("validates setup before changing the active style or marks", function()
		gf.setup()
		vim.wait(30)
		assert(#calls == 0)
		gf.setup({ highlight = { underdotted = true, sp = "#7aa2f7" } })
		wait_for(function()
			return #marks() == 2
		end)
		local group = { name = "GfReference" }
		local style = api.nvim_get_hl(0, group)
		assert(style.underdotted and style.sp == 0x7aa2f7)
		local prior = marks()
		for _, opts in ipairs({
			{ references = true },
			{ sign = "·" },
			{ highlight = true },
			{ highlight = { unknown = true } },
			{ highlight = { bold = true }, virtual_text = { file = "a\nb" } },
			{ highlight = { italic = true }, missing_parsers = "unknown" },
		}) do
			assert(not pcall(gf.setup, opts))
			assert(vim.deep_equal(prior, marks()))
			assert(vim.deep_equal(style, api.nvim_get_hl(0, group)))
		end
	end)
	it("renders linked spans and independent inline suffixes", function()
		local suffixes = { file = "ᵍᶠ", tag = "⌃]" }
		gf.setup({ highlight = { underdotted = true } })
		gf.setup({ highlight = { link = "Underlined" }, virtual_text = suffixes })
		wait_for(function()
			return #marks() == 4
		end)
		assert(api.nvim_get_hl(0, { name = "GfReference" }).link == "Underlined")
		local ends, suffix = {}, {}
		for _, m in ipairs(marks()) do
			local opts = m[4]
			assert(not opts.sign_text)
			if opts.hl_group then
				ends[m[3]] = opts.end_col
			end
			if opts.virt_text then
				suffix[m[3]] = opts.virt_text[1][1]
			end
		end
		assert(vim.deep_equal({ [0] = 5, [6] = 10 }, ends))
		assert(vim.deep_equal({ [5] = "ᵍᶠ", [10] = "⌃]" }, suffix))
		gf.setup({ virtual_text = suffixes })
		wait_for(function()
			return #marks() == 2
		end)
		for _, m in ipairs(marks()) do
			assert(m[4].virt_text and not m[4].hl_group)
		end
		gf.setup()
		assert(#marks() == 0)
	end)
	it("shares viewport coverage and refreshes edited splits without an idle crawl", function()
		local lines = {}
		for i = 1, 10000 do
			lines[i] = "first next"
		end
		api.nvim_buf_set_lines(buf, 0, -1, false, lines)
		gf.setup({ highlight = { underline = true } })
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
