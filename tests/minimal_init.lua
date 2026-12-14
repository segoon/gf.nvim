local plenary = vim.env.PLENARY_NVIM_PATH or (vim.fn.stdpath("data") .. "/lazy/plenary.nvim")
if vim.fn.filereadable(plenary .. "/lua/plenary/test_harness.lua") == 0 then
	io.stderr:write("Set PLENARY_NVIM_PATH to a plenary.nvim checkout (checked " .. plenary .. ")\n")
	vim.cmd("cquit 1")
end
vim.opt.runtimepath:prepend(".")
vim.opt.runtimepath:prepend(plenary)
vim.opt.swapfile = false
vim.opt.shadafile = "NONE"

-- Plenary invokes workers with -c, before OptionSet starts firing.
local busted = require("plenary.busted")
busted.run = vim.schedule_wrap(busted.run)
vim.cmd("filetype plugin indent off")
