describe("Runtime discovery", function()
	require("tests.editor")(before_each, after_each)

	it("reconciles declarations, diagnostics and mappings as runtime paths change", function()
		local gf = require("gf")
		local api = vim.api
		local root = vim.fs.normalize(vim.fn.tempname())
		local a, b = root .. "/a", root .. "/b"
		local function write(file, code)
			vim.fn.mkdir(vim.fs.dirname(file), "p")
			vim.fn.writefile({ code }, file)
		end
		local function declare(dir, name, code)
			write(dir .. "/lua/gf/matchers/" .. name .. ".lua", code)
		end
		local company = 'return {desc="Follow company build paths",filetypes={"companybuild"},match="company.paths"}'
		write(b .. "/gf/matchers/obsolete.lua", company)
		declare(b, "company.paths", company)
		declare(a, "arcadia/company.paths", company:gsub("Follow company build paths", "Nested"))
		declare(a, "arcadia/only_nested", company)
		declare(a, "arcadia/only_nested/helper", "error('adapter scanned')")
		declare(b, "override", company)
		declare(b, "after", company)
		declare(b, "z", company)
		declare(a, "company.paths", company:gsub("Follow company build paths", "Alternate"))
		declare(a, "after", "error('broken declaration')")
		declare(a, "no_desc", "return {match='no.desc'}")
		declare(a, "bad_match", "return {desc='Broken',match=false}")
		write(b .. "/lua/company/paths.lua", "return function(ctx) return {path=ctx.line_content} end")
		local scans = 0
		local runtime_files = api.nvim_get_runtime_file
		api.nvim_get_runtime_file = function(pattern, all)
			if pattern == "lua/gf/matchers" then
				scans = scans + 1
			end
			return runtime_files(pattern, all)
		end
		local messages = {}
		vim.notify = function(msg)
			table.insert(messages, msg)
		end
		gf.register_matcher({ name = "override", desc = "Explicit", match = "custom.override", filetypes = {} })
		vim.opt.rtp:prepend(b)
		vim.opt.rtp:prepend(a)
		local registry = gf.matchers()
		assert(not registry.obsolete and registry.only_nested and not registry.helper)
		assert(
			registry["company.paths"] and registry["company.paths"].desc == "Alternate",
			vim.inspect({
				rtp = vim.o.rtp,
				files = api.nvim_get_runtime_file("lua/gf/matchers/*.lua", true),
				messages = messages,
			})
		)
		assert(registry.after.match == "company.paths" and registry.override.desc == "Explicit")
		assert(not registry.no_desc and not registry.bad_match)
		local errors = table.concat(messages, "\n"):gsub("\\", "/")
		for _, pair in ipairs({ { "after", "broken declaration" }, { "no_desc", "desc" }, { "bad_match", "match" } }) do
			assert(
				errors:find(a .. "/lua/gf/matchers/" .. pair[1] .. ".lua", 1, true) and errors:find(pair[2], 1, true),
				errors
			)
		end
		assert(#messages == 3)
		local rows = gf._health_snapshot().matchers
		assert(
			rows[1].name == "company.paths"
				and rows[2].name == "only_nested"
				and rows[3].name == "after"
				and rows[4].name == "override"
				and rows[5].name == "z"
		)
		local report = require("tests.health_report")()
		assert(select(2, report:gsub("company%.paths  filetype:", "")) == 1 and not package.loaded["company.paths"])
		vim.cmd.enew()
		gf.register_matcher({ name = "after", desc = "Manual", match = "custom.after", filetypes = {} })
		gf.setup()
		vim.bo.filetype = "companybuild"
		local buf = api.nvim_get_current_buf()
		vim.opt.rtp:remove(a)
		assert(gf.matchers({ buffer = buf })["company.paths"].desc == "Follow company build paths")
		vim.opt.rtp:append(a)
		assert(gf.matchers()["company.paths"].desc == "Follow company build paths")
		vim.opt.rtp:remove(a)
		vim.opt.rtp:prepend(a)
		assert(gf.matchers()["company.paths"].desc == "Alternate")
		assert(gf.matchers().after.desc == "Manual" and gf.matchers().override.desc == "Explicit")
		vim.opt.rtp:remove(a)
		vim.opt.rtp:remove(b)
		assert(vim.wait(1000, function()
			return vim.fn.maparg("gf", "n") == ""
		end))
		local target = root .. "/target"
		write(target, "")
		api.nvim_buf_set_lines(buf, 0, -1, false, { target })
		vim.bo.bufhidden = "hide"
		vim.opt.rtp:prepend(b)
		assert(vim.wait(1000, function()
			return vim.fn.maparg("gf", "n") ~= ""
		end))
		assert(not package.loaded["company.paths"])
		local stable = scans
		gf.matchers()
		gf._health_snapshot()
		vim.cmd.normal("gf")
		assert(scans == stable)
		assert(require("tests.reference").at(target))
		api.nvim_set_current_buf(buf)
		vim.bo.filetype = "scratch"
		local prior = function() end
		vim.keymap.set("n", "gf", prior, { buffer = buf })
		gf.enable_matcher({ name = "company.paths", buffer = buf })
		vim.opt.rtp:remove(b)
		assert(not gf.matchers({ buffer = buf })["company.paths"])
		assert(vim.fn.maparg("gf", "n", false, true).callback == prior)
		vim.opt.rtp:prepend(b)
		assert(gf.matchers({ buffer = buf })["company.paths"])
		vim.opt.rtp:remove(b)
		gf.matchers()
		gf.disable_matcher({ name = "company.paths", buffer = buf })
		vim.opt.rtp:prepend(b)
		assert(not gf.matchers({ buffer = buf })["company.paths"])
		-- Plenary can add the project root more than once.
		vim.opt.rtp = vim.tbl_filter(function(path)
			return path ~= "." and path ~= vim.fn.getcwd()
		end, vim.opt.rtp:get())
		api.nvim_buf_set_name(buf, root .. "/ya.make")
		assert(not gf.matchers({ buffer = buf }).ya_make)

		-- Simulate startup with option events suppressed; VimEnter must repair mappings.
		vim.opt.rtp:remove(b)
		gf.matchers()
		vim.bo.filetype = "companybuild"
		vim.keymap.del("n", "gf", { buffer = buf })
		vim.o.eventignore = "OptionSet"
		vim.opt.rtp:prepend(b)
		vim.o.eventignore = ""
		api.nvim_exec_autocmds("VimEnter", {})
		assert(vim.wait(1000, function()
			return vim.fn.maparg("gf", "n") ~= ""
		end))

		local bundled = { "cmake", "makefile", "jsonschema_ref", "ya_make" }
		local function check_bundled(visible)
			local all = gf.matchers()
			for _, name in ipairs(bundled) do
				if visible then
					assert(type(all[name].match) == "function")
				else
					assert(all[name] == nil)
				end
			end
		end
		check_bundled(false)
		vim.opt.rtp:prepend(".")
		check_bundled(true)
		vim.opt.rtp:remove(".")
		check_bundled(false)
		vim.opt.rtp:prepend(".")
		check_bundled(true)
		vim.bo.filetype = ""
		gf.setup({ filetypes = { "yamake" } })
		gf.register_matcher({
			name = "other-yamake",
			desc = "Ordinary filetype provider",
			filetypes = { "yamake" },
			match = "unused",
		})
		local active = gf.matchers({ buffer = buf })
		assert(active.ya_make and not active["other-yamake"] and vim.bo.filetype == "")
		gf.setup({ filetypes = { "lua" } })
		assert(not gf.matchers({ buffer = buf }).ya_make)
		gf.setup()
		gf.register_matcher({ name = "ya_make", desc = "Replacement", filetypes = { "yamake" }, match = "unused" })
		assert(not gf.matchers({ buffer = buf }).ya_make)
	end)
end)
