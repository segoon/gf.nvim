local f = require("tests.reference")
describe("Arcadia PCI DSS navigation", function()
	require("tests.editor")(before_each, after_each)
	local root
	before_each(function()
		require("gf").setup()
		root = vim.fs.normalize(vim.fn.tempname())
	end)

	it("scopes each service ID to its declaring configuration", function()
		local source = f.write(
			root,
			"release/a.yaml",
			[[ci:
  pci-dss:
    services: {api: {}}
  releases:
    single: {pci-dss: api}
    multiple: {pci-dss: [api]}
    extended: {pci-dss: {services: api}}
    mixed:
      pci-dss:
        services:
          - api
          - {config: team/a.yaml, ids: [api]}
          - {config: team/a.yaml, ids: api}]]
		)
		local target = f.write(root, "team/a.yaml", "ci:\n  pci-dss:\n    services: {}")
		for _, row in ipairs({ 5, 6, 7, 11 }) do
			f.select(source, row, "api")
			f.jump(source, 3, 15, "<C-]>")
		end
		f.write(root, ".arcadia.root", "")
		f.select(source, 12, "team")
		f.jump(target)
		vim.api.nvim_buf_set_lines(0, 2, 3, false, { "    services:", "      api: {}" })
		for _, row in ipairs({ 12, 13 }) do
			f.select(source, row, "api")
			f.jump(target, 4, 6, "<C-]>")
		end
	end)

	it("resolves package paths from the checkout and declines unrelated fields", function()
		local source = f.write(
			root,
			"team/a.yaml",
			[=[ci:
  pci-dss:
    services:
      api: {packages: dist/one.json}
      web: {packages: [dist/two.json, dist/missing.json]}
  releases:
    run:
      pci-dss:
        permissions: {service: api}
        services: [unknown]]=]
		)
		f.select(source, 4, "dist")
		f.declines("ayaml_pci_dss")
		f.write(root, ".arcadia.root", "")
		for _, case in ipairs({ { 4, "one" }, { 5, "two" } }) do
			local path = f.write(root, "dist/" .. case[2] .. ".json", "{}")
			f.select(source, case[1], case[2])
			f.jump(path)
		end
		f.select(source, 5, "missing")
		local cursor = vim.api.nvim_win_get_cursor(0)
		vim.cmd.normal("gf")
		assert(vim.v.errmsg:find("E447", 1, true) and vim.v.errmsg:find("dist/missing.json", 1, true))
		assert(f.at(source) and vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(0)))
		f.select(source, 9, "api")
		f.declines("ayaml_pci_dss")
		f.select(source, 10, "unknown")
		assert(
			not require("gf.navigation").follow(
				"ayaml_pci_dss",
				require("gf").matchers().ayaml_pci_dss.match(require("gf.context")())
			)
		)
	end)
end)
