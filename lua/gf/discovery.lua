local validate = require("gf.validate")
local M = {}

---@param path string
---@return gf.Matcher
local function read(path)
	local spec = dofile(path)
	validate.options("discovery", spec, {
		desc = true,
		filetypes = true,
		basenames = true,
		extensions = true,
		match = true,
		discover = true,
		resolve = true,
	})
	return validate.provider("discovery", spec)
end

---List declaration files within one matcher root. Helpers live below a declaration directory.
---@param root string
---@return string[]
function M.files(root)
	local paths = {}
	for _, dir in ipairs({ root, vim.fs.joinpath(root, "arcadia") }) do
		for name, kind in vim.fs.dir(dir) do
			if (kind == "file" or kind == "link") and vim.endswith(name, ".lua") then
				paths[#paths + 1] = vim.fs.joinpath(dir, name)
			end
		end
	end
	table.sort(paths, function(a, b)
		local left, right = vim.fs.basename(a), vim.fs.basename(b)
		if left == right then
			return #a < #b
		end
		return left < right
	end)
	return paths
end

---Read each runtime root in search order and its declarations in lexical order.
---@return table<string,gf.Matcher>, string[]
function M.scan()
	local providers, order = {}, {}
	for _, root in ipairs(vim.api.nvim_get_runtime_file("lua/gf/matchers", true)) do
		for _, path in ipairs(M.files(root)) do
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
