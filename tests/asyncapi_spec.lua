local f = require("tests.reference")
describe("AsyncAPI references", function()
	require("tests.editor")(before_each, after_each)
	for _, lang in ipairs({ "json", "yaml" }) do
		it("opens a 2.x message from " .. lang, function()
			require("gf").setup()
			local root = vim.fn.tempname()
			local target = f.write(root, "messages.yaml", "components:\n  messages:\n    Order: {name: Order}")
			local ref = "./messages.yaml#/components/messages/Order"
			local body = lang == "json"
					and vim.json.encode({
						asyncapi = "2.6.0",
						channels = { orders = { publish = {
							message = { ["$ref"] = ref },
						} } },
					})
				or "asyncapi: 2.6.0\nchannels: {orders: {publish: {message: {$ref: '" .. ref .. "'}}}}"
			local source = f.write(root, "api." .. lang, body)
			f.select(source, lang == "json" and 1 or 2, "messages.yaml")
			f.jump(target, 3, 11)
		end)
		it("opens a 3.x channel with an escaped pointer in " .. lang, function()
			require("gf").setup()
			local json = lang == "json"
			local body = json
					and [[{"asyncapi":"3.0.0","channels":{"orders/new":{}},
"operations":{"send":{"channel":{"$ref":"#/channels/orders~1new"}}}}]]
				or [[asyncapi: 3.0.0
channels: {'orders/new': {}}
operations: {send: {channel: {$ref: '#/channels/orders~1new'}}}]]
			local path = f.write(vim.fn.tempname(), "api." .. lang, body)
			f.select(path, json and 2 or 3, "orders~1new")
			local line = vim.api.nvim_buf_get_lines(0, json and 0 or 1, json and 1 or 2, false)[1]
			f.jump(path, json and 1 or 2, line:find("{}", 1, true) - 1)
		end)
	end
	it("opens file-only references and distinguishes missing and remote targets", function()
		require("gf").setup()
		local root = vim.fn.tempname()
		local target = f.write(root, "message.yml", "name: Order")
		for _, ref in ipairs({ "message.yml", "absent.yml", "https://example.org/message.yml" }) do
			local path = f.write(
				root,
				ref:match("^%a+") .. ".yaml",
				"asyncapi: 2.6.0\nchannels: {orders: {publish: {message: {$ref: '" .. ref .. "'}}}}"
			)
			f.select(path, 2, ref)
			if ref == "message.yml" then
				f.jump(target, 1, 0)
			elseif ref == "absent.yml" then
				local pos = vim.api.nvim_win_get_cursor(0)
				vim.cmd.normal("gf")
				assert(vim.deep_equal(pos, vim.api.nvim_win_get_cursor(0)))
				assert(vim.v.errmsg:find("E447", 1, true))
			else
				f.declines("jsonschema_ref")
			end
		end
	end)
end)
