local f = require("tests.reference")
local ranges = require("gf.range")

describe("AI Suite frontmatter", function()
	require("tests.editor")(before_each, after_each)
	local root
	before_each(function()
		root = vim.fs.normalize(vim.fn.tempname())
		f.write(root, ".arcadia.root", "")
		require("gf").setup()
		vim.cmd("filetype on")
	end)

	---@param name string
	---@param body string
	---@return gf.Reference[]
	local function open(name, body)
		vim.cmd.edit(vim.fn.fnameescape(f.write(root, name, body)))
		local buf = vim.api.nvim_get_current_buf()
		return require("gf").matchers().aisuite.discover(ranges.new(buf, 0, 0, vim.api.nvim_buf_line_count(buf), 0))
	end

	for _, name in ipairs({ "skills/team/SKILL.md", "team/rules/local.md", "ai/artifacts/rules/team/rule.mdc" }) do
		it("follows a native hook in " .. name, function()
			local path = "ai/tools/aisuite/hooks/core"
			local line = '        - {name: démo, path: "' .. path .. '"}'
			local refs = open(
				name,
				table.concat({
					"---",
					"ya:",
					"  preset:",
					"    hooks:",
					"      aisuite:",
					"        - name: builtin",
					line,
					"  targets: {claude: {skills: [ignored]}}",
					"---",
					"```yaml",
					"skills: [ignored]",
					"```",
				}, "\n")
			)
			local col = assert(line:find(path, 1, true)) - 1
			assert(
				#refs == 1
					and vim.deep_equal(
						refs[1].range,
						ranges.new(vim.api.nvim_get_current_buf(), 6, col, 6, col + #path)
					)
			)
			vim.api.nvim_win_set_cursor(0, { 7, col })
			f.write(root, path .. "/ya.make", "")
			f.jump(root .. "/" .. path)
		end)
	end

	it("uses literal precedence including null fallback", function()
		for i, case in ipairs({
			{ "{skills: [skillstore://demo]}", "url" },
			{ "null", "preset" },
			{ "~", "preset" },
			{ '"null"', false },
		}) do
			local refs = open(
				"rules/rule" .. i .. ".md",
				"---\nya.preset: " .. case[1] .. "\nya: {preset: {extends: base}}\n---"
			)
			if case[2] then
				assert(#refs == 1 and refs[1].base == case[2])
				if case[2] == "url" then
					assert(refs[1].value == "https://skillstore.yandex-team.ru/skills/demo")
				end
			else
				assert(#refs == 0)
			end
		end
	end)

	it("preserves counted fallback for ambiguous rule globs", function()
		local refs = open("rules/parent.md", "---\nya.preset: {rules: ['team/*']}\n---")
		f.write(root, "ai/artifacts/rules/team/first.md", "")
		f.write(root, "ai/artifacts/rules/team/second.md", "")
		assert(#refs == 1)
		local matcher = require("gf").matchers().aisuite
		assert(vim.deep_equal({}, matcher.resolve(require("gf.context")(), refs[1])))
		-- Native gf sees the original token and count.
		vim.opt_local.isfname:remove("*")
		vim.opt_local.isfname:remove("/")
		f.write(root, "one/team", "")
		local second = f.write(root, "two/team", "")
		vim.opt_local.path = { root .. "/one", root .. "/two" }
		vim.api.nvim_win_set_cursor(0, { 2, refs[1].range.start_col })
		f.jump(second, nil, nil, "2gf")
	end)

	it("declines malformed headers, examples and non-rule artifacts", function()
		local header = "---\nya.preset: {extends: base}\n---"
		for _, case in ipairs({
			{ "rules/open.md", "---\nya.preset: {extends: base}" },
			{ "rules/broken.md", "---\nya.preset: {extends: base}\ninvalid: [\n---" },
			{ "rules/body.md", "Example\n```yaml\n" .. header .. "\n```" },
			{ "ai/artifacts/commands/do.md", header },
			{ "ai/artifacts/agents/do.md", header },
		}) do
			assert(#open(case[1], case[2]) == 0)
		end
	end)
end)
