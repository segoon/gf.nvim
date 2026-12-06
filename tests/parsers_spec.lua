describe("missing parser policy", function()
	local original_add, original_notify, messages
	before_each(function()
		original_add, original_notify = vim.treesitter.language.add, vim.notify
		messages = {}
		vim.treesitter.language.add = function()
			return nil, "missing"
		end
		vim.notify = function(message)
			table.insert(messages, message)
		end
		require("gf").setup()
	end)
	after_each(function()
		vim.treesitter.language.add, vim.notify = original_add, original_notify
		require("gf").setup()
	end)

	it("defaults to silent fallback", function()
		assert(not require("gf.parsers").ensure("make"))
		assert(#messages == 0)
	end)

	it("preserves hint mode after invalid setup", function()
		require("gf").setup({ missing_parsers = "hint" })
		local ok, err = pcall(function()
			require("gf").setup({ missing_parsers = false })
		end)
		assert(not ok and tostring(err):find("missing_parsers"))
		for _ = 1, 2 do
			require("gf.parsers").ensure("make")
		end
		assert(#messages == 1)
		assert(messages[1]:find("make"))
	end)

	it("accepts available grammars without an installer", function()
		vim.treesitter.language.add = function()
			return true
		end
		require("gf").setup({ missing_parsers = "install" })
		assert(#messages == 0)
	end)

	it("explains an unavailable installer and leaves optional yamake alone", function()
		require("gf").setup({ missing_parsers = "lazy_install" })
		local parsers = require("gf.parsers")
		assert(not parsers.ensure("yamake"))
		assert(not parsers.ensure("yaml"))
		assert(#messages == 1)
		assert(messages[1]:find("yaml"))
		assert(messages[1]:find("TSInstallSync"))
	end)
end)
