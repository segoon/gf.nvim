---Build a guarded matcher for the legacy ordered callback API.
---@param opts? {context?: fun(filename:string):table?}
---@return fun():boolean
return function(opts)
	return function()
		local filename = vim.api.nvim_buf_get_name(0)
		if vim.fs.basename(filename) ~= "ya.make" and vim.bo.filetype ~= "yamake" then
			return false
		end
		local ctx =
			{ bufnr = vim.api.nvim_get_current_buf(), winid = vim.api.nvim_get_current_win(), count = vim.v.count }
		return require("neogf.ya_make")(ctx, opts and opts.context or function()
			return {}
		end)
	end
end
