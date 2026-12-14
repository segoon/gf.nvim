-- Launch in a fresh Neovim process for each first-keypress case.
local reference = require("tests.reference")
local path = vim.env.LAZY_NVIM_PATH or (vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
assert(vim.uv.fs_stat(path .. "/lua/lazy/init.lua"), "Set LAZY_NVIM_PATH to a lazy.nvim checkout")
local root = vim.fn.tempname()
assert(vim.fn.getcwd() ~= root, "Run the lazy-loading fixture outside its CMake source directory")
vim.fn.mkdir(root .. "/one", "p")
vim.fn.mkdir(root .. "/two", "p")
vim.fn.writefile({}, root .. "/one/target")
vim.fn.writefile({}, root .. "/two/target")
local mode = arg[1]
local counted = mode:find("counted", 1, true) ~= nil
local policy = mode:match("^(lazy_install)") or mode:match("^(install)")
local installs = {}
if policy then
	local add = vim.treesitter.language.add
	vim.treesitter.language.add = function(lang, ...)
		if vim.tbl_contains({ "cmake", "json", "make", "yaml" }, lang) and not vim.tbl_contains(installs, lang) then
			return nil, "missing"
		end
		return add(lang, ...)
	end
	if mode:find("_lua", 1, true) then
		package.loaded["nvim-treesitter"] = {
			install = function(langs)
				return {
					wait = function()
						table.insert(installs, langs[1])
						return true
					end,
				}
			end,
		}
	else
		package.loaded["nvim-treesitter"] = {}
		vim.api.nvim_create_user_command("TSInstallSync", function(opts)
			table.insert(installs, opts.args)
		end, { nargs = 1 })
	end
end
local yamake = arg[1] == "yamake"
local source = root .. (yamake and "/ya.make" or "/CMakeLists.txt")
local line = "include(${CMAKE_CURRENT_LIST_DIR}/one/target)"
if yamake then
	line = "FILES(${CURDIR}/one/target)"
elseif counted then
	line = "target"
end
vim.fn.writefile({ line }, source)
vim.cmd.edit(vim.fn.fnameescape(source))
vim.bo.filetype = yamake and "yamake" or "cmake"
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
local plugin =
	{ dir = vim.fn.getcwd(), name = "gf.nvim", keys = { "gf", "<C-]>", "gx" }, opts = { missing_parsers = policy } }
local opened
if mode == "link" then
	vim.ui.open = function(url)
		opened = url
		return {}
	end
	plugin.config = function(_, opts)
		require("gf").register_matcher({
			name = "fixture_link",
			desc = "Follow fixture link",
			filetypes = { "cmake" },
			discover = function(q)
				return { { kind = "link", range = require("gf.range").new(q.buf, 0, 0, 0, 6) } }
			end,
			resolve = function()
				return { url = "https://example.test/" }
			end,
		})
		require("gf").setup(opts)
	end
	vim.api.nvim_win_set_cursor(0, { 1, 0 })
elseif mode == "arcadia" then
	source = root .. "/aisuite.yaml"
	vim.fn.writefile({}, root .. "/.arcadia.root")
	vim.fn.writefile({ "hooks: {aisuite: [{name: demo, path: one}]}" }, source)
	vim.cmd.edit(vim.fn.fnameescape(source))
	vim.bo.filetype = "yaml"
	vim.api.nvim_win_set_cursor(0, { 1, assert(vim.api.nvim_get_current_line():find("one}", 1, true)) - 1 })
elseif mode == "tag" then
	source = root .. "/Taskfile.yaml"
	vim.fn.writefile({ "tasks:", "  build: {}", "  run: {deps: [build]}" }, source)
	vim.cmd.edit(vim.fn.fnameescape(source))
	vim.bo.filetype = "yaml"
	vim.api.nvim_win_set_cursor(0, { 3, 15 })
elseif mode == "filetype" then
	plugin.keys = nil
	plugin.ft = { "cmake" }
	plugin.opts.style = { all = { highlight = { underdotted = true } } }
	vim.bo.filetype = ""
end
require("lazy").setup({
	{ dir = extension, lazy = true, name = "company" },
	plugin,
}, {
	root = root .. "/plugins",
	lockfile = root .. "/lock.json",
	local_spec = false,
	install = { missing = false },
	change_detection = { enabled = false },
	performance = { rtp = { reset = false } },
	readme = { enabled = false },
})
assert(not package.loaded.gf and #installs == 0)
if mode == "filetype" then
	vim.bo.filetype = "cmake"
	local ns = vim.api.nvim_create_namespace("gf.references")
	assert(vim.wait(1000, function()
		return #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, {}) > 0
	end))
	return
end
local keys = ({ tag = "<C-]>", link = "gx" })[mode] or (counted and "2gf" or "gf")
vim.api.nvim_feedkeys(vim.keycode(keys), "mx", false)
if mode == "tag" then
	assert(vim.deep_equal({ 2, 2 }, vim.api.nvim_win_get_cursor(0)))
	return
elseif mode == "link" then
	assert(opened == "https://example.test/")
	return
end
assert(package.loaded.gf)
if policy then
	local expected_installs = policy == "install" and { "cmake", "json", "make", "yaml" } or { "cmake" }
	assert(vim.deep_equal(installs, expected_installs), vim.inspect(installs))
end
assert(type(require("gf").matchers().cmake.match) == "function")
local expected = root .. (counted and "/two/target" or "/one/target")
if mode == "arcadia" then
	expected = root .. "/one"
end
assert(reference.at(expected), vim.api.nvim_buf_get_name(0))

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
	assert(reference.at(root .. "/two/target"))
end
