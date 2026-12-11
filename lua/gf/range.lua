---@class gf.Range
---@field buf integer Source buffer handle.
---@field start_row integer Zero-based line.
---@field start_col integer Zero-based byte offset.
---@field end_row integer Exclusive end line/column pair.
---@field end_col integer Zero-based byte offset.

---@alias gf.Kind "file"|"tag"|"link"
---@class gf.Reference
---@field kind gf.Kind
---@field range gf.Range

---@alias gf.Discover fun(range:gf.Range):gf.Reference[]
---@alias gf.Resolve fun(ctx:gf.Context, ref:gf.Reference):gf.Result

local M = {}

---@param buf integer
---@param sr integer
---@param sc integer
---@param er integer
---@param ec integer
---@return gf.Range
function M.new(buf, sr, sc, er, ec)
	return { buf = buf, start_row = sr, start_col = sc, end_row = er, end_col = ec }
end

---@param ar integer
---@param ac integer
---@param br integer
---@param bc integer
local function before(ar, ac, br, bc)
	return ar < br or (ar == br and ac < bc)
end

---@param a gf.Range
---@param b gf.Range
---@return boolean
function M.intersects(a, b)
	return a.buf == b.buf
		and before(a.start_row, a.start_col, b.end_row, b.end_col)
		and before(b.start_row, b.start_col, a.end_row, a.end_col)
end

---@param span gf.Range
---@param row integer
---@param col integer
---@return boolean
function M.contains(span, row, col)
	return not before(row, col, span.start_row, span.start_col) and before(row, col, span.end_row, span.end_col)
end

return M
