-- Launch in a fresh Neovim process for each first-keypress case.
local path = vim.env.LAZY_NVIM_PATH or (vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
assert(vim.uv.fs_stat(path .. "/lua/lazy/init.lua"), "Set LAZY_NVIM_PATH to a lazy.nvim checkout")
local root = vim.fn.tempname()
assert(vim.fn.getcwd() ~= root, "Run the lazy-loading fixture outside its CMake source directory")
vim.fn.mkdir(root .. "/one", "p")
vim.fn.mkdir(root .. "/two", "p")
vim.fn.writefile({}, root .. "/one/target")
vim.fn.writefile({}, root .. "/two/target")
local counted = arg[1] == "counted"
vim.fn.writefile({ counted and "target" or "include(${CMAKE_CURRENT_LIST_DIR}/one/target)" }, root .. "/CMakeLists.txt")
vim.cmd.edit(vim.fn.fnameescape(root .. "/CMakeLists.txt"))
vim.bo.filetype = "cmake"
if not counted then
	vim.api.nvim_win_set_cursor(0, { 1, 8 })
end
vim.opt.path = { root .. "/one", root .. "/two" }
vim.opt.runtimepath:prepend(path)
vim.o.loadplugins = true
local extension = root .. "/company"
vim.fn.mkdir(extension .. "/lua/gf/matchers", "p")
vim.fn.mkdir(extension .. "/lua/company", "p")
vim.fn.writefile(
	{ 'return {desc="Follow company build paths",filetypes={"companybuild"},match="company.paths"}' },
	extension .. "/lua/gf/matchers/company.paths.lua"
)
vim.fn.writefile({ "return function(ctx) return {path=ctx.line_content} end" }, extension .. "/lua/company/paths.lua")
require("lazy").setup({
	{ dir = extension, lazy = true, name = "company" },
	{ dir = vim.fn.getcwd(), name = "gf.nvim", keys = { "gf" }, opts = {} },
}, {
	root = root .. "/plugins",
	lockfile = root .. "/lock.json",
	local_spec = false,
	install = { missing = false },
	change_detection = { enabled = false },
	performance = { rtp = { reset = false } },
	readme = { enabled = false },
})
assert(not package.loaded.gf)
vim.api.nvim_feedkeys(counted and "2gf" or "gf", "mx", false)
assert(package.loaded.gf)
assert(type(require("gf").matchers().cmake.match) == "function")
local expected = root .. (counted and "/two/target" or "/one/target")
assert(vim.api.nvim_buf_get_name(0) == expected, vim.api.nvim_buf_get_name(0))

if arg[1] == "extension" then
	vim.cmd.enew()
	vim.bo.filetype = "companybuild"
	vim.bo.bufhidden = "hide"
	vim.api.nvim_buf_set_lines(0, 0, -1, false, { root .. "/two/target" })
	assert(vim.fn.maparg("gf", "n", false, true).buffer ~= 1)
	require("lazy").load({ plugins = { "company" } })
	assert(vim.wait(1000, function()
		return vim.fn.maparg("gf", "n", false, true).buffer == 1
	end))
	assert(not package.loaded["company.paths"])
	vim.api.nvim_feedkeys("gf", "mx", false)
	assert(vim.api.nvim_buf_get_name(0) == root .. "/two/target")
end
