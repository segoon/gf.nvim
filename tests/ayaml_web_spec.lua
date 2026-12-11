describe("a.yaml web navigation", function()
	require("tests.editor")(before_each, after_each)
	local f = require("tests.reference")
	local root, opened
	before_each(function()
		root = vim.fn.tempname()
		require("gf").setup()
		vim.ui.open = function(url)
			opened = url
			return {}
		end
	end)
	---@param row integer
	---@param token string
	---@param url string?
	local function check(row, token, url)
		local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
		local col = assert(line:find(token, 1, true)) - 1
		local buf = vim.api.nvim_get_current_buf()
		local refs =
			require("gf").matchers().ayaml_web.discover(require("gf.range").new(buf, row - 1, col, row - 1, col + 1))
		assert(#refs == (url and 1 or 0))
		if url then
			assert(col == refs[1].range.start_col)
			assert(col + #token == refs[1].range.end_col)
			vim.api.nvim_win_set_cursor(0, { row, col })
			opened = nil
			vim.cmd.normal("gx")
			assert(url == opened, vim.inspect(opened))
		end
	end
	it("uses the current service and repository-relative action directory", function()
		for _, dir in ipairs({ "tools/demo", "" }) do
			local path = f.write(
				root,
				(dir ~= "" and dir .. "/" or "") .. "a.yaml",
				"service: old\nci:\n  actions:\n    build: {}\nother:\n  ci: {}"
			)
			f.select(path, 2, "ci")
			vim.api.nvim_buf_set_lines(0, 0, 1, false, { "service: demo" })
			check(2, "ci", "https://a.yandex-team.ru/services/demo")
			check(4, "build")
			vim.b.gf = { source_root = root }
			check(4, "build", "https://a.yandex-team.ru/services/demo/ci/actions/launches?dir=" .. dir .. "&id=build")
			check(6, "ci")
			vim.cmd("bwipeout!")
		end
		f.select(f.write(root, "other.yaml", "service: demo\nci: {}"), 2, "ci")
		check(2, "ci")
	end)
	it("opens the selected ABC role term", function()
		local path = f.write(
			root,
			"a.yaml",
			[[arcanum:
  review:
    groups:
      - roles: ["duty, !devtools:reviewer"]
      - roles: developer]]
		)
		f.select(path, 4, "duty")
		check(4, "duty")
		check(4, "!devtools:reviewer", "https://abc.yandex-team.ru/services/devtools/team/roles#review_participants")
		vim.api.nvim_buf_set_lines(0, 0, 0, false, { "service: demo" })
		check(5, "duty", "https://abc.yandex-team.ru/services/demo/team/roles#duty")
		check(6, "developer", "https://abc.yandex-team.ru/services/demo/team/roles#developer")
	end)
	it("opens single-line secret values throughout the document", function()
		local path = f.write(
			root,
			"a.yaml",
			[[ci:
  secret: sec-ci
nested:
  tokens: ['sec-one', "sec-a/b"]
sec-key: prefix-sec-no # sec-comment
block: >-
  sec-multi
  line
arcanum:
  review:
    groups: [{roles: [sec-role]}]
escaped: "sec-a\nb"]]
		)
		f.select(path, 2, "sec-ci")
		local base = "https://yav.yandex-team.ru/secret/"
		check(2, "sec-ci", base .. "sec-ci")
		check(4, "sec-one", base .. "sec-one")
		check(4, "sec-a/b", base .. "sec-a%2Fb")
		check(5, "sec-key")
		check(5, "prefix-sec-no")
		check(5, "sec-comment")
		check(7, "sec-multi")
		check(11, "sec-role", base .. "sec-role")
		check(12, "sec-a")
	end)
end)
