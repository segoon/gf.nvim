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
	it("validates styles atomically and renders exact spans, suffixes and one sign", function()
		gf.setup()
		vim.wait(30)
		assert(vim.deep_equal(0, #calls))
		gf.setup({ references = true })
		wait_for(function()
			return #marks() == 2
		end)
		assert(not pcall(gf.setup, { references = { sign = "wide" } }))
		assert(vim.deep_equal(2, #marks()))
		gf.setup({ references = { virtual_text = { file = "ᵍᶠ", tag = "⌃]" }, sign = "·" } })
		wait_for(function()
			return #marks() == 5
		end)
		local signs, ends, suffix = 0, {}, {}
		for _, m in ipairs(marks()) do
			local opts = m[4]
			if opts.sign_text then
				signs = signs + 1
			end
			if opts.hl_group then
				ends[m[3]] = opts.end_col
			end
			if opts.virt_text then
				suffix[m[3]] = opts.virt_text[1][1]
			end
		end
		assert(vim.deep_equal(1, signs))
		assert(vim.deep_equal({ [0] = 5, [6] = 10 }, ends))
		assert(vim.deep_equal({ [5] = "ᵍᶠ", [10] = "⌃]" }, suffix))
		gf.setup({ references = false })
		assert(vim.deep_equal({}, marks()))
	end)
	it("shares viewport coverage and refreshes edited splits without an idle crawl", function()
		local lines = {}
		for i = 1, 10000 do
			lines[i] = "first next"
		end
		api.nvim_buf_set_lines(buf, 0, -1, false, lines)
		gf.setup({ references = true })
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
