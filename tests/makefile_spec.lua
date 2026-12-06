describe("Make navigation", function()
	require("tests.editor")(before_each, after_each)
	local root, fixture, select_ref
	before_each(function()
		local gf = require("gf")
		gf.setup()
		root = vim.fs.normalize(vim.fn.tempname())
		vim.fn.mkdir(root .. "/module", "p")
		vim.o.hidden = true

		function fixture(name)
			vim.cmd.enew()
			vim.api.nvim_buf_set_name(0, root .. "/module/" .. name .. ".mk")
			vim.bo.filetype = "make"
			vim.b.gf = { make_curdir = root }
		end

		function select_ref(lines, row, needle)
			vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
			vim.api.nvim_win_set_cursor(0, { row, assert(lines[row]:find(needle, 1, true)) - 1 })
			local ctx = require("gf.context")()
			return gf.matchers().makefile.match(ctx), ctx
		end
	end)
	it("recognizes includes, prerequisites, assignments and recipe syntax", function()
		fixture("test")
		for _, prefix in ipairs({ "include ", "app: ", "CONFIG := " }) do
			local line = prefix .. "$(CURDIR)/first $(CURDIR)/second"
			for _, needle in ipairs({ "$(CURDIR)/second", "second" }) do
				assert(select_ref({ line }, 1, needle).path == root .. "/module/second")
			end
		end
		for _, line in ipairs({
			"# include $(CURDIR)/bad",
			"X := ok # $(CURDIR)/bad",
			"app: $(CURDIR)/*.c",
			"include $(CURDIR)/$(NAME)",
		}) do
			assert(vim.tbl_isempty(select_ref({ line }, 1, "CURDIR")))
		end
		local function recipe()
			local lines = { "app:", '\tcat é $(CURDIR)/first "$(CURDIR)/sécond file" # $(CURDIR)/comment' }
			for _, needle in ipairs({ "$(CURDIR)/sécond", "écond file" }) do
				assert(select_ref(lines, 2, needle).path == root .. "/module/sécond file")
			end
			assert(vim.tbl_isempty(select_ref(lines, 2, "comment")))
			return require("gf.context")():parse_treesitter({ lang = { "make", "bash" } }).lang
		end
		vim.treesitter.query.set("make", "injections", "")
		fixture("plain")
		assert(recipe() == "make")
		if vim.treesitter.get_parser(0, "bash", { error = false }) then
			vim.treesitter.query.set(
				"make",
				"injections",
				'((shell_text) @injection.content (#set! injection.language "bash") (#set! injection.include-children))'
			)
			fixture("injected")
			assert(recipe() == "bash")
		end
	end)
	it("falls back with the original count when the parser is missing", function()
		fixture("fallback")
		local get_parser = vim.treesitter.get_parser
		vim.treesitter.get_parser = function()
			return nil
		end
		assert(vim.tbl_isempty(select_ref({ "include $(CURDIR)/absent" }, 1, "CURDIR")))
		vim.opt_local.path = { root, root .. "/module" }
		for _, path in ipairs({ root .. "/target", root .. "/module/target" }) do
			vim.fn.writefile({}, path)
		end
		select_ref({ "include target" }, 1, "target")
		vim.cmd.normal("2gf")
		assert(require("tests.reference").at(root .. "/module/target"))
		vim.treesitter.get_parser = get_parser
		vim.cmd.enew()
		vim.bo.filetype = "make"
		assert(vim.tbl_isempty(select_ref({ "include $(CURDIR)/absent" }, 1, "CURDIR")))
	end)
end)
