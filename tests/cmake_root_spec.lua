describe("CMake installation root", function()
	require("tests.editor")(before_each, after_each)
	local fixture
	before_each(function()
		local windows = vim.fn.has("win32") == 1
		fixture = vim.fn.tempname() .. (windows and ".exe" or "")
		local result = vim.system({ windows and "gcc" or "cc", "tests/cmake_fixture.c", "-o", fixture }):wait()
		assert(result.code == 0, result.stderr)
	end)
	after_each(function()
		vim.fn.delete(fixture)
	end)
	local root, log, target, success, executable, select_ref, line
	before_each(function()
		root = vim.fs.normalize(vim.fn.tempname())
		log = root .. "/calls"
		local bin = root .. "/bin"
		target = root .. "/Modules/unit.cmake"
		vim.fn.mkdir(bin, "p")
		vim.fn.mkdir(root .. "/Modules", "p")
		vim.fn.writefile({}, target)
		vim.env.GF_TEST_CMAKE_ROOT = root

		---@param directory string
		---@param command string
		function executable(directory, command)
			vim.fn.mkdir(directory, "p")
			local path = vim.fs.joinpath(directory, vim.fn.has("win32") == 1 and "cmake.exe" or "cmake")
			assert(vim.uv.fs_copyfile(fixture, path))
			vim.env.GF_TEST_CMAKE_MODE = command
		end
		success = "success"
		executable(bin, success)
		vim.env.PATH = bin
		local gf = require("gf")
		gf.setup()
		assert(gf.matchers().cmake)
		require("tests.health_report")()
		vim.cmd.enew()
		vim.api.nvim_buf_set_name(0, root .. "/module.cmake")
		vim.bo.filetype = "cmake"
		function select_ref(text, needle)
			vim.api.nvim_buf_set_lines(0, 0, -1, false, { text })
			vim.api.nvim_win_set_cursor(0, { 1, assert(text:find(needle, 1, true)) - 1 })
			return gf.matchers().cmake.match(require("gf.context")())
		end
		line = [[include("${CMAKE_ROOT}/Modules/unit.cmake" "${PROJECT_SOURCE_DIR}/other")]]
	end)
	it("declines without a parser and preserves counted native fallback", function()
		local get_parser = vim.treesitter.get_parser
		vim.treesitter.get_parser = function()
			return nil
		end
		assert(vim.tbl_isempty(select_ref(line, "unit")))
		assert(vim.fn.filereadable(log) == 0)
		vim.bo.bufhidden = "hide"
		local source = vim.api.nvim_get_current_buf()
		for _, dir in ipairs({ "one", "two" }) do
			vim.fn.mkdir(root .. "/" .. dir, "p")
			vim.fn.writefile({}, root .. "/" .. dir .. "/target")
		end
		vim.opt_local.path = { root .. "/one", root .. "/two" }
		select_ref("include(target)", "target")
		vim.cmd.normal("2gf")
		assert(require("tests.reference").at(root .. "/two/target"))
		vim.api.nvim_set_current_buf(source)
		vim.treesitter.get_parser = get_parser
	end)
	it("discovers root references without invoking cmake", function()
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
		local refs =
			require("gf").matchers().cmake.discover(require("gf.range").new(vim.api.nvim_get_current_buf(), 0, 0, 1, 0))
		assert(#refs == 2 and vim.fn.filereadable(log) == 0)
	end)
	it("queries only selected root references and caches successful probes", function()
		for _, text in ipairs({
			"include([=[${CMAKE_ROOT}/unit]=])",
			'#[=[ include("${CMAKE_ROOT}/unit") ]=]',
			'include("${CMAKE_ROOT}/unit${MORE}")',
			'include("${CMAKE_ROOT}/unit*.cmake")',
		}) do
			assert(vim.tbl_isempty(select_ref(text, "unit")))
		end
		local quoted = [[include("${CMAKE_ROOT}/unit" "${PROJECT_SOURCE_DIR}/some file")]]
		for _, needle in ipairs({ "PROJECT_SOURCE_DIR", "some file" }) do
			assert(select_ref(quoted, needle).path == root .. "/some file")
		end
		assert(select_ref(line, "other").path == root .. "/other")
		for _, var in ipairs({ "CMAKE_SYSROOT", "Foo_ROOT" }) do
			assert(vim.tbl_isempty(select_ref("include(${" .. var .. "}/x)", var)))
		end
		assert(vim.fn.filereadable(log) == 0)
		assert(select_ref(line, "CMAKE_ROOT").path == target)
		assert(select_ref(line, "unit").path == target)
		assert(#vim.fn.readfile(log) == 1)

		local other = root .. "/other-bin"
		vim.fn.mkdir(other, "p")
		vim.env.PATH = other
		assert(vim.tbl_isempty(select_ref(line, "unit")))
		executable(other, "fail")
		assert(vim.tbl_isempty(select_ref(line, "unit")))
		executable(other, "relative")
		assert(vim.tbl_isempty(select_ref(line, "unit")))
		executable(other, success)
		assert(select_ref(line, "unit").path == target)
		assert(#vim.fn.readfile(log) == 4)
	end)
end)
