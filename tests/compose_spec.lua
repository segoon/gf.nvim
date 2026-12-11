local f = require("tests.reference")
describe("Compose services", function()
	require("tests.editor")(before_each, after_each)
	local root, source
	before_each(function()
		require("gf").setup()
		root = vim.fs.normalize(vim.fn.tempname())
		source = f.write(
			root,
			"compose.yaml",
			[[services:
  'db': {}
  app: {depends_on: [db]}
  queue:
    depends_on:
      db: {condition: service_started}
  local: {extends: db}
  child: {extends: {file: common.yml, service: web}}]]
		)
	end)
	for _, row in ipairs({ 3, 6, 7 }) do
		it("selects the service declaration from line " .. row, function()
			f.select(source, row, "db")
			f.jump(source, 2, 2, "<C-]>")
		end)
	end
	it("uses the live services in an explicit file", function()
		local dest = f.write(root, "common.yml", "services: {}")
		f.select(dest, 1, "services")
		vim.o.hidden = true
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "services: {web: {}}" })
		f.select(source, 8, "web")
		f.jump(dest, 1, 11, "<C-]>")
		f.select(source, 8, "common.yml")
		f.jump(dest)
	end)
	it("declines an override without base context", function()
		local path =
			f.write(root, "compose.override.yml", "services: {child: {extends: {file: common.yml, service: web}}}")
		f.select(path, 1, "web")
		f.declines("compose")
	end)
	it("follows an absolute inheritance file from an override", function()
		local dest = f.write(root, "external/common.yml", "services:\n  web: {}")
		local override = f.write(
			root,
			"config/compose.override.yml",
			("services: {child: {extends: {file: '%s', service: web}}}"):format(vim.fs.normalize(dest))
		)
		for _, needle in ipairs({ "common.yml", "web" }) do
			f.select(override, 1, needle)
			f.jump(vim.fn.fnamemodify(dest, ":p"), needle == "web" and 2 or nil, 2, needle == "web" and "<C-]>" or "gf")
		end
	end)
	it("declines remote inheritance files", function()
		source = f.write(
			root,
			"compose.yaml",
			"services: {child: {extends: {file: 'https://example.test/common.yml', service: web}}}"
		)
		f.select(source, 1, "common.yml")
		f.declines("compose")
	end)
end)
