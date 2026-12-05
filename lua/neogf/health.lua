local M = {}

---@param title string
---@param rows string[]
local function section(title, rows)
	vim.health.start(title)
	if #rows == 0 then
		vim.health.info("none")
	else
		for _, row in ipairs(rows) do
			vim.health.info(row)
		end
	end
end

---Report registered providers and their configured activation scopes.
function M.check()
	local state = require("neogf")._health_snapshot()
	local matchers = {}
	for _, matcher in ipairs(state.matchers) do
		local scope = #matcher.filetypes > 0 and table.concat(matcher.filetypes, ", ") or "explicit-only"
		local provider = "Lua callback"
		if matcher.module then
			provider = ("module: %s (%s)"):format(matcher.module, matcher.loaded and "loaded" or "deferred")
		end
		table.insert(matchers, ("%s  filetype: %s  %s"):format(matcher.name, scope, provider))
	end
	section("Registered matchers", matchers)
	section("Filetypes", state.filetypes)
	local buffers = {}
	for _, buffer in ipairs(state.buffers) do
		table.insert(buffers, ("%d: %s"):format(buffer.bufnr, table.concat(buffer.labels, ", ")))
	end
	section("Buffers", buffers)
end

return M
