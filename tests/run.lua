if vim.fn.has("win32") == 1 then
	assert(not vim.o.shellslash and vim.fs.normalize(vim.fn.tempname()):match("^%a:/"), "Expected native Windows paths")
end
require("plenary.test_harness").test_directory("tests", { minimal_init = "tests/minimal_init.lua" })
