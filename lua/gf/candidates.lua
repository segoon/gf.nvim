local ranges = require("gf.range")
local M = {}

---Visit matching nodes from trees intersecting the requested source range.
---@param range gf.Range
---@param queries table<string,string>
---@param visit fun(node:TSNode, lang:string)
---@param fallback_lang? string
function M.nodes(range, queries, visit, fallback_lang)
	local buf = range.buf
	local host = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
	local parser
	if host and queries[host] then
		parser = require("gf.parsers").get(buf, host)
	else
		parser = vim.treesitter.get_parser(buf, nil, { error = false })
		if not parser and fallback_lang then
			parser = require("gf.parsers").get(buf, fallback_lang)
		end
	end
	if not parser then
		return
	end
	local last = range.end_row + (range.end_col > 0 and 1 or 0)
	parser:parse({ range.start_row, range.start_col, range.end_row, range.end_col })
	parser:for_each_tree(function(tree, langtree)
		local lang = langtree:lang()
		if queries[lang] then
			local query = vim.treesitter.query.parse(lang, queries[lang])
			for _, node in query:iter_captures(tree:root(), buf, range.start_row, last) do
				if not node:has_error() then
					visit(node, lang)
				end
			end
		end
	end)
end

---@param refs gf.Reference[]
---@param query gf.Range
---@param kind gf.Kind?
---@param span gf.Range
function M.add(refs, query, kind, span)
	if kind and (span.start_row < span.end_row or span.start_col < span.end_col) and ranges.intersects(query, span) then
		refs[#refs + 1] = { kind = kind, range = span }
	end
end

---@param node TSNode
---@param buf integer
---@param quoted boolean
---@return gf.Range
function M.span(node, buf, quoted)
	local sr, sc, er, ec = node:range()
	return ranges.new(buf, sr, sc + (quoted and 1 or 0), er, ec - (quoted and 1 or 0))
end

return M
