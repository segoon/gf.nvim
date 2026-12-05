vim.opt.runtimepath:prepend(".")
local n = require("gf")
n.setup()
local root = vim.fn.tempname()
local function file(path, lines)
	path = root .. "/" .. path
	vim.fn.mkdir(vim.fs.dirname(path), "p")
	vim.fn.writefile(lines or {}, path)
	return path
end
local function origin(path, ft, lines, row, needle, opts)
	vim.cmd.edit(vim.fn.fnameescape(file(path, lines)))
	vim.bo.filetype = ft
	vim.b.gf = opts
	vim.api.nvim_win_set_cursor(0, { row, assert(lines[row]:find(needle, 1, true)) - 1 })
end
local function jump(path, pos)
	vim.cmd.normal("gf")
	assert(vim.api.nvim_buf_get_name(0) == root .. "/" .. path, vim.api.nvim_buf_get_name(0))
	if pos then
		assert(vim.deep_equal(vim.api.nvim_win_get_cursor(0), pos), vim.inspect(vim.api.nvim_win_get_cursor(0)))
	end
end
local function missing(needle)
	local buf, pos = vim.api.nvim_get_current_buf(), vim.api.nvim_win_get_cursor(0)
	vim.v.errmsg = ""
	local ok, err = pcall(vim.cmd.normal, "gf")
	local message = ok and vim.v.errmsg or tostring(err)
	assert(message:find(needle, 1, true), message)
	assert(buf == vim.api.nvim_get_current_buf() and vim.deep_equal(pos, vim.api.nvim_win_get_cursor(0)))
end
local function declined(name)
	assert(vim.deep_equal(require("gf.matchers." .. name .. ".init")(require("gf.context")()), {}))
end
file("cm/helper file")
origin("cm/module.cmake", "cmake", { 'include("${UNKNOWN}/a" "${CMAKE_CURRENT_LIST_DIR}/helper file")' }, 1, "helper")
jump("cm/helper file")
for _, var in ipairs({ "SOURCE", "BINARY" }) do
	local dir = var:lower()
	file(dir .. "/target")
	local opts = { ["cmake_" .. dir .. "_dir"] = root .. "/" .. dir }
	origin("cm/module.cmake", "cmake", { "${CMAKE_CURRENT_" .. var .. "_DIR}/target" }, 1, var, opts)
	jump(dir .. "/target")
end
origin("cm/module.cmake", "cmake", { "${CMAKE_CURRENT_LIST_DIR}/absent" }, 1, "absent")
missing(root .. "/cm/absent")
for _, var in ipairs({ "UNKNOWN", "CMAKE_CURRENT_BINARY_DIR" }) do
	origin("cm/module.cmake", "cmake", { "${" .. var .. "}/target" }, 1, var)
	declined("cmake")
end
file("inc/mk/rules.mk")
for _, dir in ipairs({ "one", "two" }) do
	file(dir .. "/mk/rules.mk")
	origin(
		"inc/" .. dir .. ".mk",
		"make",
		{ "include $(CURDIR)/mk/rules.mk" },
		1,
		"rules",
		{ make_curdir = root .. "/" .. dir }
	)
	jump(dir .. "/mk/rules.mk")
end
origin("inc/m.mk", "make", { "$(CURDIR)/absent" }, 1, "CURDIR")
declined("makefile")
vim.b.gf = { make_curdir = root }
missing(root .. "/absent")
local schema = { "id:", "  $id: nested/resource.json", "  a/b:", '    "~x": [zero, one]', '  $ref: "#/a~1b/%7E0x/1"' }
origin("schema.yaml", "yaml", schema, 5, "a~1b")
jump("schema.yaml", { 4, 17 })
file("nested/items.json", { '{"items":[42]}' })
schema[5] = "  $ref: items.json#/items/0"
origin("schema.yaml", "yaml", schema, 5, "items")
jump("nested/items.json", { 1, 10 })
file("models.yaml", { "items:", "  - first" })
origin("api.json", "json", { '{"$ref":"models.yaml#/items/0"}' }, 1, "models")
jump("models.yaml", { 2, 4 })
for _, ref in ipairs({ "models.yaml#", "models.yaml" }) do
	origin("api.json", "json", { '{"$ref":"' .. ref .. '"}' }, 1, "models")
	jump("models.yaml", { 1, 0 })
end
for _, ref in ipairs({ "models.yaml#/absent", "absent.yaml" }) do
	origin("api.json", "json", { '{"$ref":"' .. ref .. '"}' }, 1, "yaml")
	missing("absent")
end
for _, line in ipairs({ '{"other":"models.yaml"}', '{"$ref":"https://example.org/models.yaml"}' }) do
	origin("api.json", "json", { line }, 1, "models")
	declined("schema_ref")
end
local resolved = vim.system(
	{ "node", "-p", "require('path').dirname(require.resolve('typescript/package.json'))" },
	{ text = true }
):wait()
local ts = assert(
	vim.env.GF_TEST_TYPESCRIPT or (resolved.code == 0 and vim.trim(resolved.stdout)),
	"Set GF_TEST_TYPESCRIPT to an installed typescript package directory"
)
for _, project in ipairs({ "alpha", "beta" }) do
	local target = project .. "/src/x.tsx"
	file(target)
	file(project .. "/base.json", { '{"compilerOptions":{"jsx":"preserve","paths":{"@app/*":["missing/*","src/*"]}}}' })
	file(project .. "/tsconfig.json", { '{"extends":"./base.json"}' })
	vim.fn.mkdir(root .. "/" .. project .. "/node_modules", "p")
	assert(vim.uv.fs_symlink(ts, root .. "/" .. project .. "/node_modules/typescript"))
	origin(project .. "/view.tsx", "typescriptreact", { 'import X from "@app/x";' }, 1, "@app")
	jump(target)
end
origin("alpha/view.tsx", "typescriptreact", { 'import X from "@app/nope";' }, 1, "@app")
missing("nope")
origin("alpha/view.ts", "typescript", { 'import X from "elsewhere";' }, 1, "elsewhere")
declined("typescript")
origin("empty/view.ts", "typescript", { 'import X from "@app/x";' }, 1, "@app")
declined("typescript")

origin("custom.txt", "custom", { "$(CURDIR)/mk/rules.mk" }, 1, "rules", { make_curdir = root .. "/one" })
n.enable_matcher({ name = "makefile", buffer = 0 })
jump("one/mk/rules.mk")
origin(
	"cm/module.cmake",
	"cmake",
	{ "function(example)", "include(${CMAKE_CURRENT_LIST_DIR}/target)", "endfunction()" },
	2,
	"target"
)
declined("cmake")
origin("alpha/view.ts", "typescript", { 'import X from "@app/x";' }, 1, "@app", { typescript_config = "absent.json" })
declined("typescript")
vim.o.hidden = true
origin("models.yaml", "yaml", { "items: []" }, 1, "items")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "items:", "  - unsaved" })
origin("ref.json", "json", { '{"$ref":"models.yaml#/items/0"}' }, 1, "models")
jump("models.yaml", { 2, 4 })
