local t = require("gf.formats.json_yaml")
local M = {}

---@param ctx gf.Context
---@return gf.ScalarSelection?
function M.selection(ctx)
	local name = ctx.filename and vim.fs.basename(ctx.filename)
	if name ~= "a.yaml" and not (name and name:match("%.a%.yaml$")) then
		return
	end
	local s = t.selection(ctx)
	if s and not s.key and s.value ~= "" and not s.value:find("${", 1, true) then
		return s
	end
end

---Match exact YAML ancestry. A star selects a mapping key and # a sequence item.
---@param path (string|integer)[]
---@param pattern string
---@return boolean
function M.is(path, pattern)
	local i = 0
	for part in pattern:gmatch("[^/]+") do
		i = i + 1
		if part == "*" then
			if type(path[i]) ~= "string" then
				return false
			end
		elseif part == "#" then
			if type(path[i]) ~= "number" then
				return false
			end
		elseif path[i] ~= part then
			return false
		end
	end
	return i == #path
end

---@param ctx gf.Context
---@param path string?
---@return string?
function M.repo_path(ctx, path)
	if not path or path == "" or path:find("[\\:%c]") or path:find("${", 1, true) then
		return
	end
	for part in path:gmatch("[^/]+") do
		if part == ".." then
			return
		end
	end
	local root = (vim.b[ctx.bufnr].gf or {}).source_root or vim.fs.root(ctx.filename, ".arcadia.root")
	return root and vim.fs.joinpath(root, path)
end

---@param node TSNode?
---@param buf integer
---@param ... string
---@return TSNode?
function M.get(node, buf, ...)
	for _, name in ipairs({ ... }) do
		node = t.lookup(node, name, buf)
	end
	return node
end

---@param path string?
---@param find fun(root:TSNode, buf:integer):TSNode?
---@return gf.Result
function M.symbol(path, find)
	if not path then
		return {}
	end
	return {
		path = path,
		locate = function(buf)
			local root = t.root(buf, "yaml")
			local node = root and find(root, buf)
			return node and t.position(node, "") or {}
		end,
	}
end

return M
