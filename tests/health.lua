vim.opt.runtimepath:prepend(".")
local neogf = require("neogf")
local function snapshot()
	return neogf._health_snapshot()
end
local function equal(actual, expected)
	assert(vim.deep_equal(actual, expected), vim.inspect(actual))
end
local function unexpected()
	error("health executed provider code")
end
package.preload["test.deferred"] = unexpected
neogf.register_matcher({ name = "deferred", filetypes = {}, match = "test.deferred" })
neogf.register_matcher({ name = "company.paths", filetypes = { "companybuild", "other" }, match = unexpected })
equal(snapshot().filetypes, { "setup pending" })
local matchers = snapshot().matchers
equal(matchers[1].name, "ya_make")
equal(matchers[6], { name = "deferred", filetypes = {}, module = "test.deferred", loaded = false })
equal(matchers[7], { name = "company.paths", filetypes = { "companybuild", "other" } })
matchers[7].filetypes[1] = "changed"
equal(snapshot().matchers[7].filetypes[1], "companybuild")
package.loaded["test.deferred"] = unexpected
assert(snapshot().matchers[6].loaded)
package.loaded["test.deferred"] = nil
neogf.setup({ matchers = {} })
equal(snapshot().filetypes, { "legacy mode" })
neogf.setup({ filetypes = {} })
equal(snapshot().filetypes, {})
neogf.setup()
equal(snapshot().filetypes, { "*" })
local api = vim.api
local a = api.nvim_get_current_buf()
vim.bo[a].filetype = "yamake"
local b = api.nvim_create_buf(true, false)
vim.bo[b].filetype = "companybuild"
api.nvim_create_buf(true, false)
neogf.enable_matcher({ filetype = "yamake", buffer = b })
neogf.enable_matcher({ name = "company.paths", buffer = b })
equal(snapshot().buffers, {
	{ bufnr = a, labels = { "yamake" } },
	{ bufnr = b, labels = { "companybuild", "yamake", "name=company.paths" } },
})
neogf.setup({ filetypes = { "yamake", "companybuild" } })
equal(snapshot().filetypes, { "yamake", "companybuild" })
local function report()
	vim.cmd("checkhealth neogf")
	return table.concat(api.nvim_buf_get_lines(0, 0, -1, false), "\n")
end
local output = report()
for _, name in ipairs({ "cmake", "schema_ref", "makefile", "typescript" }) do
	assert(output:find("module: neogf." .. name .. " (deferred)", 1, true), output)
	assert(not package.loaded["neogf." .. name])
end
for _, text in ipairs({
	"Registered matchers",
	"Filetypes",
	"Buffers",
	"deferred  filetype: explicit-only  module: test.deferred (deferred)",
	"company.paths  filetype: companybuild, other  Lua callback",
	a .. ": yamake",
	b .. ": companybuild, yamake, name=company.paths",
}) do
	assert(output:find(text, 1, true), output)
end
neogf.setup()
local wildcard = report():match("Filetypes(.-)Buffers")
assert(wildcard and wildcard:match("%*") and not wildcard:find("yamake"), wildcard)
assert(not package.loaded["test.deferred"])
