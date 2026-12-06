---Read the completed report, including on editors that render it asynchronously.
---@return string
return function()
	vim.cmd("checkhealth gf")
	local buf = vim.api.nvim_get_current_buf()
	assert(
		vim.wait(3000, function()
			return vim.bo[buf].filetype == "checkhealth" and not vim.bo[buf].modifiable
		end),
		"Timed out waiting for :checkhealth gf"
	)
	return table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
end
