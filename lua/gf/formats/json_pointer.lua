local M = {}
local document = require("gf.formats.json_yaml")

---@param root TSNode
---@param pointer string Decoded URI pointer.
---@param buf integer
---@return table
function M.position(root, pointer, buf)
	local node = root
	if pointer ~= "" then
		for _, part in ipairs(vim.split(pointer:sub(2), "/", { plain = true })) do
			if part:find("~[^01]") or part:sub(-1) == "~" then
				node = nil
				break
			end
			node = document.lookup(node, (part:gsub("~1", "/"):gsub("~0", "~")), buf)
			if not node then
				break
			end
		end
	end
	node = document.unwrap(node)
	if not node then
		return { error = "gf: unresolved JSON Pointer #" .. pointer }
	end
	local row, col = node:start()
	return { line = row + 1, col = col + 1 }
end
return M
