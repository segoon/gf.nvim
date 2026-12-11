local f = require("tests.reference")
local docs = {
	yaml = [[openapi: 3.1.0
paths:
  /pets:
    get:
      operationId: listPets
      responses:
        '200':
          links: {next: {operationId: listPets}}
components:
  links: {next: {operationId: listPets}}
  examples: {next: {value: {operationId: listPets}}}]],
	json = [[{"openapi":"3.0.3","paths":{"/pets":{"get":{
"operationId":"listPets",
"responses":{"200":{"links":{"next":{"operationId":"listPets"}}}}}}},
"components":{"links":{"next":{"operationId":"listPets"}},
"examples":{"next":{"value":{"operationId":"listPets"}}}}}]],
}
describe("OpenAPI Link Objects", function()
	require("tests.editor")(before_each, after_each)
	for lang, body in pairs(docs) do
		it("follows inline and reusable " .. lang .. " links only", function()
			require("gf").setup()
			local path = f.write(vim.fn.tempname(), "api." .. lang, body)
			local yaml = lang == "yaml"
			for _, row in ipairs(yaml and { 8, 10 } or { 3, 4 }) do
				f.select(path, row, "listPets")
				f.jump(path, yaml and 5 or 2, yaml and 19 or 14, "<C-]>")
			end
			for _, row in ipairs(yaml and { 5, 11 } or { 2, 5 }) do
				f.select(path, row, "listPets")
				f.declines("openapi_link")
			end
		end)
	end
	it("identifies an ambiguous ID at the source", function()
		require("gf").setup()
		local body = docs.yaml:gsub("  /pets:", "  /other: {post: {operationId: listPets}}\n  /pets:")
		local path = f.write(vim.fn.tempname(), "api.yaml", body)
		f.select(path, 11, "listPets")
		local cursor = vim.api.nvim_win_get_cursor(0)
		vim.cmd.normal(vim.keycode("<C-]>"))
		assert(vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(0)))
		assert(vim.v.errmsg:match("ambiguous.*listPets"))
	end)
end)
