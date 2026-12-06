describe("missing parser policy", function()
	local original_add, original_notify, messages
	local module = "nvim-treesitter"
	local loaded, preload, probes
	before_each(function()
		loaded, preload = package.loaded[module], package.preload[module]
		package.loaded[module], probes = nil, 0
		package.preload[module] = function()
			probes = probes + 1
			return {}
		end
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
		package.loaded[module], package.preload[module] = loaded, preload
		vim.treesitter.language.add, vim.notify = original_add, original_notify
		require("gf").setup()
	end)

	it("defaults to silent fallback", function()
		assert(not require("gf.parsers").ensure("make"))
		assert(#messages == 0)
		assert(probes == 0)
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
		assert(probes == 0)
	end)

	it("accepts available grammars without an installer", function()
		vim.treesitter.language.add = function()
			return true
		end
		require("gf").setup({ missing_parsers = "install" })
		assert(#messages == 0)
		assert(probes == 0)
	end)

	describe("automatic installer selection", function()
		local calls, available
		before_each(function()
			calls, available = {}, false
			vim.api.nvim_create_user_command("TSInstallSync", function(opts)
				table.insert(calls, "legacy:" .. opts.args)
				available = true
			end, { nargs = 1 })
			vim.treesitter.language.add = function()
				return available, "unloadable"
			end
			require("gf").setup({ missing_parsers = "lazy_install" })
		end)
		after_each(function()
			vim.api.nvim_del_user_command("TSInstallSync")
		end)
		it("uses the legacy command when the module lacks install", function()
			assert(require("gf.parsers").ensure("yaml"))
			assert(vim.deep_equal(calls, { "legacy:yaml" }))
		end)
		it("prefers the Lua installer and waits for completion", function()
			package.loaded[module] = {
				install = function(langs)
					assert(vim.deep_equal(langs, { "yaml" }))
					return {
						wait = function(_, timeout)
							assert(timeout == 300000)
							available = true
							return true
						end,
					}
				end,
			}
			assert(require("gf.parsers").ensure("yaml"))
			assert(#calls == 0 and #messages == 0)
		end)
		for _, cause in ipairs({ "timeout", "invocation", "unloadable", "reported failure" }) do
			it("reports " .. cause .. " and retries only on a later operation", function()
				package.loaded[module] = {
					install = function()
						table.insert(calls, "lua")
						if cause == "invocation" then
							error(cause)
						end
						return {
							wait = function()
								if cause == "timeout" then
									error(cause)
								end
								return cause ~= "reported failure"
							end,
						}
					end,
				}
				local parsers = require("gf.parsers")
				assert(not parsers.ensure("yaml") and not parsers.ensure("yaml"))
				assert(#messages == 1 and messages[1]:find("yaml") and messages[1]:find(cause, 1, true))
				parsers.begin()
				assert(not parsers.ensure("yaml"))
				assert(vim.deep_equal(calls, { "lua", "lua" }))
			end)
		end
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
