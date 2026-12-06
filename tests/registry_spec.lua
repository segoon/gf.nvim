describe("Matcher registry", function()
	require("tests.editor")(before_each, after_each)

	it("validates descriptions and returns independent snapshots", function()
		local gf = require("gf")
		local function callback()
			return {}
		end
		local registration = { name = "private", desc = "Follow company paths", filetypes = {}, match = callback }
		gf.register_matcher(registration)
		for _, name in ipairs({ "new", "private" }) do
			for _, value in ipairs({ false, "", "  ", 42 }) do
				local ok, err = pcall(gf.register_matcher, { name = name, desc = value or nil, match = "bad.module" })
				assert(not ok and err:find("gf.register_matcher: desc", 1, true))
			end
		end
		local all = gf.matchers()
		assert(not all.new and all.private.match == callback and all.private.desc == registration.desc)
		for _, name in ipairs({ "cmake", "jsonschema_ref", "makefile", "ya_make" }) do
			assert(all[name].desc:find("%S") and type(all[name].match) == "function")
		end
		all.jsonschema_ref.filetypes[1] = "changed"
		all.private.desc = ""
		assert(gf.matchers().jsonschema_ref.filetypes[1] == "json" and gf.matchers().private.desc == registration.desc)
	end)
	it("filters replacements by filetypes and explicit buffer activation", function()
		local gf = require("gf")
		local function callback()
			return {}
		end
		local registration = { name = "private", desc = "Follow company paths", filetypes = {}, match = callback }
		gf.register_matcher(registration)
		assert(vim.tbl_isempty(gf.matchers({ buffer = 0 })))
		gf.register_matcher({ name = "any", desc = "First", match = callback })
		gf.register_matcher({ name = "any", desc = "Second", match = callback })
		local union = gf.matchers({ filetypes = { "yaml", "make" } })
		assert(
			union.jsonschema_ref
				and union.makefile
				and union.any.desc == "Second"
				and not union.private
				and not union.cmake
		)
		assert(vim.tbl_isempty(gf.matchers({ filetypes = {} })))
		gf.setup()
		vim.bo.filetype = "scratch"
		gf.enable_matcher({ name = "jsonschema_ref", buffer = 0 })
		local other = vim.api.nvim_create_buf(true, false)
		assert(not gf.matchers({ buffer = other }).jsonschema_ref)
		assert(gf.matchers({ buffer = 0, filetypes = { "yaml" } }).jsonschema_ref)
		assert(not gf.matchers({ buffer = 0, filetypes = { "scratch" } }).jsonschema_ref)
	end)
	it("rejects invalid filters", function()
		local gf = require("gf")
		for _, opts in ipairs({
			false,
			{ unknown = true },
			{ buffer = -1 },
			{ filetypes = "yaml" },
			{ filetypes = { "" } },
		}) do
			local ok, err = pcall(gf.matchers, opts)
			assert(not ok and err:find("gf.matchers", 1, true))
		end
	end)
end)
