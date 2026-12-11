local validate = require("gf.validate")
local M = {}

---@param path string
---@return gf.Matcher
local function read(path)
	local spec = dofile(path)
	validate.options(
		"discovery",
		spec,
		{ desc = true, filetypes = true, basenames = true, match = true, discover = true, resolve = true }
	)
	return validate.provider("discovery", spec)
end

---Read each runtime root in search order and its declarations in lexical order.
---@return table<string,gf.Matcher>, string[]
function M.scan()
	local groups, dirs = {}, {}
	for _, path in ipairs(vim.api.nvim_get_runtime_file("lua/gf/matchers/*.lua", true)) do
		local dir = vim.fs.dirname(path)
		if not groups[dir] then
			groups[dir] = {}
			table.insert(dirs, dir)
		end
		table.insert(groups[dir], path)
	end
	local providers, order = {}, {}
	for _, dir in ipairs(dirs) do
		local paths = groups[dir]
		table.sort(paths)
		for _, path in ipairs(paths) do
			local name = vim.fs.basename(path):sub(1, -5)
			if not providers[name] then
				local ok, provider = pcall(read, path)
				if ok then
					providers[name] = provider
					table.insert(order, name)
				else
					vim.notify(("gf: %s: %s"):format(path, provider), vim.log.levels.ERROR)
				end
			end
		end
	end
	return providers, order
end

return M
