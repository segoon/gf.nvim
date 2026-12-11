local f = require("tests.reference")
local fixture = [=[arcanum:
  review:
    groups:
      - name: developers
        roles: developer
      - name: old
    rules:
      - reviewers: {name: developers }
        subpaths: developers
      - reviewers: [{name: unknown}, {name: 'new team'}]]=]

describe("Arcanum review group navigation", function()
	require("tests.editor")(before_each, after_each)
	local root, source
	before_each(function()
		require("gf").setup()
		root = vim.fs.normalize(vim.fn.tempname())
		source = f.write(root, "a.yaml", fixture)
	end)

	it("jumps to the selected group's name in the current buffer", function()
		f.select(source, 8, "developers")
		f.jump(source, 4, 14, "<C-]>")
		f.select(source, 10, "new team")
		vim.api.nvim_buf_set_lines(0, 5, 6, false, { '      - name: "new team"' })
		f.jump(source, 6, 14, "<C-]>")
	end)

	it("declines missing names, filters, roles and unrelated filenames", function()
		for _, case in ipairs({ { 10, "unknown" }, { 5, "developer" }, { 9, "developers" } }) do
			f.select(source, case[1], case[2])
			f.declines("ayaml_review_groups")
		end
		f.select(f.write(root, "example.a.yaml", fixture), 8, "developers")
		f.declines("ayaml_review_groups")
	end)

	it("preserves counted fallback for duplicate names", function()
		f.select(source, 8, "developers")
		vim.api.nvim_buf_set_lines(0, 5, 6, false, { "      - name: developers" })
		f.declines("ayaml_review_groups")
		for _, dir in ipairs({ "one", "two" }) do
			f.write(root, dir .. "/developers", "")
		end
		vim.bo.path = root .. "/one," .. root .. "/two"
		vim.cmd.normal("2gf")
		assert(f.at(root .. "/two/developers"))
	end)
end)
