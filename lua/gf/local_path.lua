---Resolve a local filesystem reference against its optional base directory.
---@param path string
---@param base string?
---@return string?
return function(path, base)
	local absolute = vim.fn.isabsolutepath(path) == 1
	if path:match("^%a[%w+.-]*:") and not (absolute and path:match("^%a:[/\\]")) then
		return nil
	end
	if absolute then
		return path
	end
	return base and vim.fs.joinpath(base, path)
end
