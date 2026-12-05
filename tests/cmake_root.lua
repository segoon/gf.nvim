vim.opt.runtimepath:prepend(vim.fn.getcwd())
local root = vim.fn.tempname()
local log = root .. "/calls"
local bin = root .. "/bin"
local target = root .. "/Modules/unit.cmake"
vim.fn.mkdir(bin, "p")
vim.fn.mkdir(root .. "/Modules", "p")
vim.fn.writefile({}, target)
vim.env.GF_TEST_CMAKE_ROOT = root

---@param directory string
---@param command string
local function executable(directory, command)
	vim.fn.mkdir(directory, "p")
	local path = directory .. "/cmake"
	vim.fn.writefile(
		{ "#!/bin/sh", 'echo call >> "$GF_TEST_CMAKE_ROOT/calls"', '[ "$1" = "-P" ] && [ -f "$2" ] || exit 1', command },
		path
	)
	assert(vim.fn.setfperm(path, "rwx------") == 1)
end
local success = [[echo "gf.nvim CMAKE_ROOT=$GF_TEST_CMAKE_ROOT" >&2]]
executable(bin, success)
vim.env.PATH = bin
local gf = require("gf")
gf.setup()
assert(gf.matchers().cmake)
vim.cmd("checkhealth gf")
vim.cmd.enew()
vim.api.nvim_buf_set_name(0, root .. "/module.cmake")
vim.bo.filetype = "cmake"
local function select_ref(line, needle)
	vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
	vim.api.nvim_win_set_cursor(0, { 1, assert(line:find(needle, 1, true)) - 1 })
	return gf.matchers().cmake.match(require("gf.context")())
end
local line = [[include("${CMAKE_ROOT}/Modules/unit.cmake" "${PROJECT_SOURCE_DIR}/other")]]
assert(select_ref(line, "other").path == root .. "/other")
for _, var in ipairs({ "CMAKE_SYSROOT", "Foo_ROOT" }) do
	assert(vim.tbl_isempty(select_ref("${" .. var .. "}/x", var)))
end
assert(vim.fn.filereadable(log) == 0)
assert(select_ref(line, "CMAKE_ROOT").path == target)
assert(select_ref(line, "unit").path == target)
assert(#vim.fn.readfile(log) == 1)

local other = root .. "/other-bin"
vim.fn.mkdir(other, "p")
vim.env.PATH = other
assert(vim.tbl_isempty(select_ref(line, "unit")))
executable(other, "exit 1")
assert(vim.tbl_isempty(select_ref(line, "unit")))
executable(other, [[echo 'gf.nvim CMAKE_ROOT=relative' >&2]])
assert(vim.tbl_isempty(select_ref(line, "unit")))
executable(other, success)
assert(select_ref(line, "unit").path == target)
assert(#vim.fn.readfile(log) == 4)
