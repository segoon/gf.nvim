vim.opt.runtimepath:prepend(".")

---Find a unique standalone marker in the binary-mode readfile result.
---@param lines string[]
---@param marker string
---@return integer
local function marker_line(lines, marker)
	local position
	for i, line in ipairs(lines) do
		if line:gsub("\r$", "") == marker then
			assert(not position, "Duplicate README marker: " .. marker)
			position = i
		end
	end
	return assert(position, "Missing README marker: " .. marker)
end

---@param value string
---@return string
local function cell(value)
	return (value:gsub("[\r\n]+", " "):gsub("|", "\\|"))
end

local lines = vim.fn.readfile("README.md", "b")
local first = marker_line(lines, "<!-- BEGIN BUILT-IN MATCHERS -->")
local last = marker_line(lines, "<!-- END BUILT-IN MATCHERS -->")
assert(first < last, "README index markers are reversed")

local rows = { "", "| Matcher | Filetypes | Description |", "| --- | --- | --- |" }
local paths = vim.fn.glob("lua/gf/matchers/*.lua", false, true)
local declarations = {}
for _, path in ipairs(paths) do
	declarations[vim.fn.fnamemodify(path, ":t:r")] = dofile(path)
end
for _, name in ipairs(vim.fn.sort(vim.tbl_keys(declarations))) do
	local entry = declarations[name]
	local types = entry.filetypes or { "*" }
	local scope = #types == 0 and "Explicit activation" or table.concat(types, ", ")
	table.insert(rows, ("| `%s` | %s | %s |"):format(cell(name), cell(scope), cell(entry.desc)))
end
table.insert(rows, "")

local result = vim.list_slice(lines, 1, first)
local ending = lines[first]:match("\r$") or ""
for _, row in ipairs(rows) do
	table.insert(result, row .. ending)
end
vim.list_extend(result, vim.list_slice(lines, last))
if not vim.deep_equal(result, lines) then
	assert(arg[1] ~= "--check", "README matcher index is stale. Run make readme-index.")
	assert(vim.fn.writefile(result, "README.md", "b") == 0, "Could not update README.md")
end
