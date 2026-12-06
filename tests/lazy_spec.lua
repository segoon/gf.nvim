describe("lazy.nvim first keypress", function()
	for _, mode in ipairs({ "yamake", "handled", "counted", "extension" }) do
		it("loads gf.nvim and follows the " .. mode .. " reference", function()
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
