-- Run from the repository root with nvim --headless -u NONE -l tests/ya_make.lua
vim.opt.runtimepath:prepend(".")
local neogf = require("neogf")
local matcher = require("neogf.matchers.ya_make")
local tmp = vim.fn.tempname()
local function write(path, lines)
	vim.fn.mkdir(vim.fs.dirname(path), "p")
	assert(vim.fn.writefile(lines or {}, path) == 0)
end

local function edit(path)
	vim.cmd.edit(vim.fn.fnameescape(path))
end

local compound = "${ARCADIA_ROOT}/${MODDIR}/config file"
local line = 'FILES("${CURDIR}/other" "' .. compound .. '")'
local start = assert(line:find(compound, 1, true))
local a, b = tmp .. "/a", tmp .. "/b"
for _, root in ipairs({ a, b }) do
	write(root .. "/.arcadia.root")
	write(root .. "/mod/config file")
	write(root .. "/mod/ya.make", {
		line,
		"${CURDIR}/config",
		"${BINDIR}/generated.h",
		"${ARCADIA_BUILD_ROOT}/${MODDIR}/generated.h",
		"plain",
		"${MODDIR}/config",
		"${UNKNOWN}/file",
	})
	write(root .. "/mod/config")
	write(root .. "/mod/plain")
end
local function select(root, row, col)
	edit(root .. "/mod/ya.make")
	vim.api.nvim_win_set_cursor(0, { row, col or 0 })
end
local function at(path)
	assert(vim.api.nvim_buf_get_name(0) == path, vim.api.nvim_buf_get_name(0))
end

neogf.setup({ matchers = { matcher() } })
for _, root in ipairs({ a, b }) do
	for col = start - 1, start + #compound - 2 do
		select(root, 1, col)
		neogf.gf()
		at(root .. "/mod/config file")
	end
	select(root, 2)
	vim.cmd.normal("gf")
	at(root .. "/mod/config")
end

local build = tmp .. "/build"
write(build .. "/mod/generated.h")
local ctx = { build_root = build, relative_base = a }
local configured = matcher({
	context = function()
		return ctx
	end,
})
for _, row in ipairs({ 3, 4, 6 }) do
	select(a, row)
	assert(configured())
	at(row == 6 and a .. "/mod/config" or build .. "/mod/generated.h")
end
select(a, 3)
assert(matcher()() == false)
select(a, 7)
assert(configured() == false)
write(a .. "/common.inc", { "${CURDIR}/config" })
edit(a .. "/common.inc")
assert(configured() == false)
vim.bo.filetype = "yamake"
assert(configured() == false)
ctx.module_dir = a .. "/mod"
assert(configured())
at(a .. "/mod/config")

local later = 0
neogf.setup({ matchers = {
	matcher(),
	function()
		later = later + 1
	end,
} })
select(a, 1, 10)
write(b .. "/mod/other")
vim.opt.path = { b .. "/mod", a .. "/mod" }
local cursor = vim.api.nvim_win_get_cursor(0)
neogf.gf()
at(a .. "/mod/ya.make")
assert(vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(0)))
assert(vim.v.errmsg == "E447: Can't find file \"" .. a .. '/mod/other" in path')
assert(later == 0)
select(a, 5)
vim.cmd.normal("2gf")
at(a .. "/mod/plain")
assert(later == 1)

neogf.setup({ matchers = {} })
select(a, 2)
local ok, err = pcall(neogf.gf)
assert(not ok and err:find("E447", 1, true))
vim.fn.delete(tmp, "rf")
