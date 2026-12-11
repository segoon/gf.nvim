-- Restore the editor between cases in the same Plenary worker.
---@return fun() restore
local function snapshot()
	local rtp, cwd = vim.o.runtimepath, vim.fn.getcwd()
	local open, notify = vim.ui.open, vim.notify
	local get_parser, runtime_files = vim.treesitter.get_parser, vim.api.nvim_get_runtime_file
	local path, hidden, isfname = vim.o.path, vim.o.hidden, vim.o.isfname
	local cmake_mode = vim.env.GF_TEST_CMAKE_MODE
	local env_path, cmake_root = vim.env.PATH, vim.env.GF_TEST_CMAKE_ROOT
	return function()
		vim.ui.open, vim.notify = open, notify
		vim.treesitter.get_parser, vim.api.nvim_get_runtime_file = get_parser, runtime_files
		vim.env.GF_TEST_CMAKE_MODE = cmake_mode
		vim.env.PATH, vim.env.GF_TEST_CMAKE_ROOT = env_path, cmake_root
		for _, group in ipairs({ "gf_discovery", "gf_activation", "gf_decorations" }) do
			pcall(vim.api.nvim_del_augroup_by_name, group)
		end
		vim.o.runtimepath = rtp
		vim.cmd.lcd(vim.fn.fnameescape(cwd))
		vim.cmd("silent! %bwipeout!")
		vim.o.path, vim.o.hidden, vim.o.isfname = path, hidden, isfname
		for name in pairs(package.loaded) do
			if name == "gf" or name:match("^gf%.") then
				package.loaded[name] = nil
			end
		end
	end
end

---@param before_each fun(callback: fun())
---@param after_each fun(callback: fun())
return function(before_each, after_each)
	local restore
	before_each(function()
		restore = snapshot()
	end)
	after_each(function()
		restore()
	end)
end
