local windows = vim.fn.has("win32") == 1
local site = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "parser")
vim.fn.mkdir(site, "p")

---@param args string[]
local function run(args)
	local result = vim.system(args, { text = true }):wait()
	assert(result.code == 0, table.concat(args, " ") .. "\n" .. (result.stderr or ""))
end

for _, entry in ipairs(vim.fn.readfile("scripts/ci-parsers.tsv")) do
	local lang, repo, revision = unpack(vim.split(entry, "\t"))
	if not vim.treesitter.language.add(lang) then
		local dir = vim.fn.tempname()
		vim.fn.mkdir(dir, "p")
		local archive = vim.fs.joinpath(dir, "grammar.tar.gz")
		run({
			"curl",
			"-fsSL",
			"--retry",
			"3",
			"-o",
			archive,
			("https://codeload.github.com/%s/tar.gz/%s"):format(repo, revision),
		})
		run({ "tar", "-xzf", archive, "-C", dir, "--strip-components=1" })
		local src = vim.fs.joinpath(dir, "src")
		local args = { windows and "gcc" or "cc", "-O2", "-shared", "-I" .. src, vim.fs.joinpath(src, "parser.c") }
		if not windows then
			table.insert(args, "-fPIC")
		end
		local scanner = vim.fs.joinpath(src, "scanner.c")
		if vim.uv.fs_stat(scanner) then
			table.insert(args, scanner)
		end
		vim.list_extend(args, { "-o", vim.fs.joinpath(site, lang .. (windows and ".dll" or ".so")) })
		run(args)
		assert(vim.treesitter.language.add(lang), "Cannot load Tree-sitter parser: " .. lang)
	end
end
for _, lang in ipairs({ "lua", "markdown" }) do
	assert(vim.treesitter.language.add(lang), "Cannot load bundled Tree-sitter parser: " .. lang)
end
assert(vim.treesitter.query.get("markdown", "injections"), "Missing Markdown injection query")
