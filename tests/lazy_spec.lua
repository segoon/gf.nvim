describe("lazy.nvim first keypress", function()
	for _, mode in ipairs({
		"yamake",
		"arcadia",
		"handled",
		"tag",
		"link",
		"filetype",
		"counted",
		"extension",
		"install",
		"lazy_install",
		"install_counted",
		"lazy_install_counted",
		"lazy_install_lua",
		"lazy_install_lua_counted",
	}) do
		local run = (mode ~= "yamake" or vim.treesitter.language.add("yamake")) and it or pending
		run("loads gf.nvim and follows the " .. mode .. " reference", function()
			local result = vim.system({
				vim.v.progpath,
				"--headless",
				"-u",
				"NONE",
				"-i",
				"NONE",
				"-l",
				"tests/lazy.lua",
				mode,
			}, { text = true }):wait()
			assert(result.code == 0, (result.stderr or "") .. (result.stdout or ""))
		end)
	end
end)
