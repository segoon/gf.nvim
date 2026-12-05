vim.opt.runtimepath:prepend(".")
local api = vim.api
local gf = require("gf")
local work = 0
local old = vim.treesitter.get_parser
vim.treesitter.get_parser = function(...)
	work = work + 1
	return old(...)
end
local inspect, hit
local function read(ctx)
	local value = ctx:parse_treesitter()
	assert(value == ctx:parse_treesitter())
	return value
end
gf.register_matcher({
	name = "first",
	desc = "Read cursor syntax",
	match = function(ctx)
		if inspect then
			hit = read(ctx)
		end
		return {}
	end,
})
gf.register_matcher({
	name = "second",
	desc = "Use syntax or text",
	match = function(ctx)
		if inspect then
			assert(hit == read(ctx))
		end
		return { url = "test:done" }
	end,
})
vim.ui.open = function()
	return {}
end
gf.setup()
gf.matchers()
gf._health_snapshot()
local body = 'local café = "ok"'
api.nvim_buf_set_lines(0, 0, -1, false, { body })
api.nvim_win_set_cursor(0, { 1, body:find("ok", 1, true) - 1 })
gf.gf()
assert(work == 0)
inspect = true
vim.bo.filetype = "no_such_gf_parser"
gf.gf()
assert(hit == nil and work == 1)
vim.bo.filetype = "lua"
gf.gf()
assert(
	hit and hit.lang == "lua" and hit.text == "ok" and hit.node:type() == "string_content" and work == 2,
	vim.inspect(hit)
)
vim.bo.filetype = "markdown"
api.nvim_buf_set_lines(0, 0, -1, false, { "```lua", "local identifier = 3", "```" })
api.nvim_win_set_cursor(0, { 2, 7 })
gf.gf()
assert(hit and hit.lang == "lua" and hit.text == "identifier", vim.inspect(hit))
api.nvim_buf_set_lines(0, 0, -1, false, { "" })
gf.gf()
assert(hit == nil)
