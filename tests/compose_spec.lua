local f = require("tests.reference")
describe("Compose services", function()
	require("tests.editor")(before_each, after_each)
	local root, source
	before_each(function()
		require("gf").setup()
		root = vim.fn.tempname()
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
			f.jump(source, 2, 2)
		end)
	end
	it("uses the live services in an explicit file", function()
		local dest = f.write(root, "common.yml", "services: {}")
		f.select(dest, 1, "services")
		vim.o.hidden = true
		vim.api.nvim_buf_set_lines(0, 0, -1, false, { "services: {web: {}}" })
		f.select(source, 8, "web")
		f.jump(dest, 1, 11)
		f.select(source, 8, "common.yml")
		f.jump(dest)
	end)
	it("declines an override without base context", function()
		local path =
			f.write(root, "compose.override.yml", "services: {child: {extends: {file: common.yml, service: web}}}")
		f.select(path, 1, "web")
		f.declines("compose")
	end)
end)
