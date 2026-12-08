describe("Health diagnostics", function()
	require("tests.editor")(before_each, after_each)

	it("reports provider metadata and active buffers without invoking matchers", function()
		local gf = require("gf")
		local function snapshot()
			return gf._health_snapshot()
		end
		local function equal(actual, expected)
			assert(vim.deep_equal(actual, expected), vim.inspect(actual))
		end
		local function unexpected()
			error("health executed provider code")
		end
		package.preload["test.deferred"] = unexpected
		gf.register_matcher({ name = "deferred", desc = "Exercise deferred", filetypes = {}, match = "test.deferred" })
		gf.register_matcher({
			name = "company.paths",
			desc = "Exercise company.paths",
			filetypes = { "companybuild", "other" },
			match = unexpected,
		})
		equal(snapshot().filetypes, { "setup pending" })
		local matchers = snapshot().matchers
		assert(gf.matchers().schema_ref == nil and gf.matchers().jsonschema_ref)
		assert(vim.tbl_contains(
			vim.tbl_map(function(m)
				return m.name
			end, matchers),
			"jsonschema_ref"
		))
		local bundled = vim.tbl_map(function(m)
			return m.name
		end, vim.list_slice(matchers, 1, #matchers - 2))
		equal(bundled, vim.fn.sort(vim.deepcopy(bundled)))
		equal(matchers[#matchers - 1], { name = "deferred", filetypes = {}, module = "test.deferred", loaded = false })
		equal(matchers[#matchers], { name = "company.paths", filetypes = { "companybuild", "other" } })
		matchers[#matchers].filetypes[1] = "changed"
		equal(snapshot().matchers[#matchers].filetypes[1], "companybuild")
		package.loaded["test.deferred"] = unexpected
		assert(snapshot().matchers[#matchers - 1].loaded)
		package.loaded["test.deferred"] = nil
		gf.setup({ filetypes = {} })
		equal(snapshot().filetypes, {})
		gf.setup()
		equal(snapshot().filetypes, { "*" })
		local api = vim.api
		local a = api.nvim_get_current_buf()
		vim.bo[a].filetype = "yamake"
		local b = api.nvim_create_buf(true, false)
		vim.bo[b].filetype = "companybuild"
		api.nvim_create_buf(true, false)
		gf.enable_matcher({ filetype = "yamake", buffer = b })
		gf.enable_matcher({ name = "company.paths", buffer = b })
		equal(snapshot().buffers, {
			{ bufnr = a, labels = { "yamake" } },
			{ bufnr = b, labels = { "companybuild", "yamake", "name=company.paths" } },
		})
		gf.setup({ filetypes = { "yamake", "companybuild" } })
		equal(snapshot().filetypes, { "yamake", "companybuild" })
		local report = require("tests.health_report")
		local output = report()
		assert(output:find("ya_make  filetype: yamake  Lua callback", 1, true), output)
		for _, text in ipairs({
			"Registered matchers",
			"Filetypes",
			"Buffers",
			"deferred  filetype: explicit-only  module: test.deferred (deferred)",
			"company.paths  filetype: companybuild, other  Lua callback",
			a .. ": yamake",
			b .. ": companybuild, yamake, name=company.paths",
		}) do
			assert(output:find(text, 1, true), output)
		end
		gf.setup()
		local wildcard = report():match("Filetypes(.-)Buffers")
		assert(wildcard and wildcard:match("%*") and not wildcard:find("yamake"), wildcard)
		assert(not package.loaded["test.deferred"])
	end)
end)
