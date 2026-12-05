local M = {}

---Find the string capture of the match containing the one-based cursor byte.
---@param line string
---@param col integer
---@param pattern string
---@return string?
function M.capture_at(line, col, pattern)
	local start = 1
	while start <= #line do
		local first, last, capture = line:find(pattern, start)
		if not first or first > col then
			return nil
		end
		if col <= last then
			return capture
		end
		start = math.max(last + 1, first + 1)
	end
	return nil
end

---Expand captured names once. Each name must resolve to a string.
---@param text string
---@param pattern string
---@param lookup fun(name:string):string?
---@return string?
function M.expand(text, pattern, lookup)
	local complete = true
	local expanded, count = text:gsub(pattern, function(name)
		local value = lookup(name)
		if value == nil then
			complete = false
		end
		return value
	end)
	if complete and count > 0 then
		return expanded
	end
	return nil
end

return M
