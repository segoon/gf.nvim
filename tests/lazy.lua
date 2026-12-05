-- Launch in a fresh Neovim process for each first-keypress case.
local path = vim.env.LAZY_NVIM_PATH or (vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
assert(vim.uv.fs_stat(path .. "/lua/lazy/init.lua"), "Set LAZY_NVIM_PATH to a lazy.nvim checkout")
local root = vim.fn.tempname()
vim.fn.mkdir(root .. "/one", "p")
vim.fn.mkdir(root .. "/two", "p")
vim.fn.writefile({}, root .. "/one/target")
vim.fn.writefile({}, root .. "/two/target")
local counted = arg[1] == "counted"
vim.fn.writefile({ counted and "target" or "${CMAKE_CURRENT_LIST_DIR}/one/target" }, root .. "/CMakeLists.txt")
vim.cmd.edit(vim.fn.fnameescape(root .. "/CMakeLists.txt"))
vim.bo.filetype = "cmake"
vim.opt.path = { root .. "/one", root .. "/two" }
vim.opt.runtimepath:prepend(path)
vim.o.loadplugins = true
require("lazy").setup({
	{ dir = vim.fn.getcwd(), name = "neogf.nvim", keys = { "gf" }, opts = {} },
}, {
	root = root .. "/plugins",
	lockfile = root .. "/lock.json",
	local_spec = false,
	install = { missing = false },
	change_detection = { enabled = false },
	performance = { rtp = { reset = false } },
	readme = { enabled = false },
})
assert(not package.loaded.neogf)
vim.api.nvim_feedkeys(counted and "2gf" or "gf", "mx", false)
assert(package.loaded.neogf)
local expected = root .. (counted and "/two/target" or "/one/target")
assert(vim.api.nvim_buf_get_name(0) == expected, vim.api.nvim_buf_get_name(0))
