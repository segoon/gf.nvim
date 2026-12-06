local f = require("tests.reference")
describe("JSON Schema static anchors", function()
	require("tests.editor")(before_each, after_each)
	local source, root
	before_each(function()
		require("gf").setup()
		root = vim.fn.tempname()
		source = f.write(
			root,
			"schema.yaml",
			[[$defs:
  parent: {$anchor: item}
  child:
    $id: child.json
    properties:
      target: {$anchor: item}
    $ref: '#item'
examples: [{$anchor: item}]
$ref: '#%69tem']]
		)
	end)
	it("selects the anchor in the enclosing resource", function()
		f.select(source, 7, "#item")
		f.jump(source, 6, 14)
	end)
	it("excludes child resources and annotation data", function()
		f.select(source, 9, "%69tem")
		f.jump(source, 2, 10)
	end)
	it("opens the anchored schema in an explicit file", function()
		local path = f.write(root, "models.json", '{"$defs":{"pet":{"$anchor":"pet"}}}')
		local ref = f.write(root, "ref.json", '{"$ref":"models.json#pet"}')
		f.select(ref, 1, "#pet")
		f.jump(path, 1, 16)
	end)
	for _, duplicate in ipairs({ true, false }) do
		it(duplicate and "reports duplicate anchors" or "reports a missing anchor", function()
			local name = duplicate and "item" or "missing"
			local ref = f.write(root, "bad.yaml", "allOf: [{$anchor: item}, {$anchor: item}]\n$ref: '#" .. name .. "'")
			f.select(ref, 2, "#")
			local pos = vim.api.nvim_win_get_cursor(0)
			vim.cmd.normal("gf")
			assert(vim.deep_equal(pos, vim.api.nvim_win_get_cursor(0)))
			assert(vim.v.errmsg:match((duplicate and "ambiguous" or "unresolved") .. ".*" .. name))
		end)
	end
end)
