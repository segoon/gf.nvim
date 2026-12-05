vim.opt.runtimepath:prepend(".")
local gf = require("gf")
local function callback()
	return true
end
local registration = { name = "private", desc = "Follow company paths", filetypes = {}, match = callback }
gf.register_matcher(registration)
for _, name in ipairs({ "new", "private" }) do
	for _, value in ipairs({ false, "", "  ", 42 }) do
		local ok, err = pcall(gf.register_matcher, { name = name, desc = value or nil, match = "bad.module" })
		assert(not ok and err:find("gf.register_matcher: desc", 1, true))
	end
end
local all = gf.matchers()
assert(not all.new and all.private.match == callback and all.private.desc == registration.desc)
for _, name in ipairs({ "cmake", "schema_ref", "typescript", "makefile", "ya_make" }) do
	assert(all[name].desc:find("%S") and not package.loaded[all[name].match])
end
all.schema_ref.filetypes[1] = "changed"
all.private.desc = ""
assert(gf.matchers().schema_ref.filetypes[1] == "json" and gf.matchers().private.desc == registration.desc)
assert(vim.tbl_isempty(gf.matchers({ buffer = 0 })))
gf.register_matcher({ name = "any", desc = "First", match = callback })
gf.register_matcher({ name = "any", desc = "Second", match = callback })
local union = gf.matchers({ filetypes = { "yaml", "make" } })
assert(union.schema_ref and union.makefile and union.any.desc == "Second" and not union.private and not union.cmake)
assert(vim.tbl_isempty(gf.matchers({ filetypes = {} })))
gf.setup()
vim.bo.filetype = "scratch"
gf.enable_matcher({ name = "schema_ref", buffer = 0 })
local other = vim.api.nvim_create_buf(true, false)
assert(not gf.matchers({ buffer = other }).schema_ref)
assert(gf.matchers({ buffer = 0, filetypes = { "yaml" } }).schema_ref)
assert(not gf.matchers({ buffer = 0, filetypes = { "scratch" } }).schema_ref)
for _, opts in ipairs({ false, { unknown = true }, { buffer = -1 }, { filetypes = "yaml" }, { filetypes = { "" } } }) do
	local ok, err = pcall(gf.matchers, opts)
	assert(not ok and err:find("gf.matchers", 1, true))
end
gf.setup({ matchers = {} })
assert(vim.tbl_isempty(gf.matchers({ buffer = 0 })) and gf.matchers().any)
