describe("a.yaml web navigation", function()
	require("tests.editor")(before_each, after_each)
	local f = require("tests.reference")
	local root, opened
	before_each(function()
		root = vim.fn.tempname()
		require("gf").setup()
		vim.ui.open = function(url)
			opened = url
			return {}
		end
	end)
	---@param row integer
	---@param token string
	---@param url string?
	local function check(row, token, url)
		local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]
		local col = assert(line:find(token, 1, true)) - 1
		local buf = vim.api.nvim_get_current_buf()
		local refs =
			require("gf").matchers().ayaml_web.discover(require("gf.range").new(buf, row - 1, col, row - 1, col + 1))
		assert(#refs == (url and 1 or 0))
		if url then
			assert(col == refs[1].range.start_col)
			assert(col + #token == refs[1].range.end_col)
			vim.api.nvim_win_set_cursor(0, { row, col })
			opened = nil
			vim.cmd.normal("gx")
			assert(url == opened, vim.inspect(opened))
		end
	end
	it("opens Tasklets accounts in shared and inline runtimes", function()
		local path = f.write(
			root,
			"a.yaml",
			[[shared:
  tasklet_runtime:
    tasklet:
      account_name: /root/generic/monium_agent # shared
runtime:
  tasklet:
    account_name: "/root/generic/demo" # inline]]
		)
		f.select(path, 4, "monium_agent")
		local base = "https://a.yandex-team.ru/tasklets/configuration?resource=account&name=%2Froot%2Fgeneric%2F"
		check(4, "/root/generic/monium_agent", base .. "monium_agent")
		check(7, "/root/generic/demo", base .. "demo")
	end)
	it("declines unsupported Tasklets account selections", function()
		local path = f.write(
			root,
			"a.yaml",
			[[tasklet:
  account_name: /root/demo # comment
other: {account_name: /root/demo}
jobs:
  - tasklet: {account_name: generic/demo}
  - tasklet: {account_name: /root/}
  - tasklet:
      account_name: >-
        /root/generic
        demo
  - tasklet: {account_name: "/root/${account}"}]]
		)
		f.select(path, 2, "account_name")
		check(2, "account_name")
		check(2, "comment")
		check(3, "/root/demo")
		check(5, "generic/demo")
		check(6, "/root/")
		check(9, "/root/generic")
		check(11, "/root/")
		f.select(f.write(root, "other.yaml", "tasklet: {account_name: /root/demo}"), 1, "/root/demo")
		check(1, "/root/demo")
	end)
	it("uses the current service and repository-relative action directory", function()
		for _, dir in ipairs({ "tools/demo", "" }) do
			local path = f.write(
				root,
				(dir ~= "" and dir .. "/" or "") .. "a.yaml",
				"service: old\nci:\n  actions:\n    build: {}\nother:\n  ci: {}"
			)
			f.select(path, 2, "ci")
			vim.api.nvim_buf_set_lines(0, 0, 1, false, { "service: demo" })
			check(1, "demo", "https://abc.yandex-team.ru/services/demo")
			check(2, "ci", "https://a.yandex-team.ru/services/demo")
			check(4, "build")
			vim.b.gf = { source_root = root }
			check(4, "build", "https://a.yandex-team.ru/services/demo/ci/actions/launches?dir=" .. dir .. "&id=build")
			check(6, "ci")
			vim.cmd("bwipeout!")
		end
		f.select(f.write(root, "other.yaml", "service: demo\nci: {}"), 2, "ci")
		check(2, "ci")
	end)
	it("opens tenant CI pages, nested services, Sandbox resources and YAV fragments", function()
		f.select(
			f.write(
				root,
				"tools/a.yaml",
				[[service: demo
ci:
  releases: {"ship now": {}}
  includes: {service: alias}
perms: {service: other}
sandbox: {container_resource: 12345678901234567890}
porto_layers: ["007"]
token: "sec-ABCDEFGHIJKLMNOPQRSTUVWXYZ#a b"]]
			),
			1,
			"demo"
		)
		vim.b.gf = { source_root = root, tenant = "mobile/foo" }
		check(2, "ci", "https://a.yandex-team.ru/services/demo?tenant=mobile%2Ffoo")
		check(
			3,
			"ship now",
			"https://a.yandex-team.ru/services/demo/ci/releases/timeline?dir=tools&id=ship%20now&tenant=mobile%2Ffoo"
		)
		check(4, "alias")
		check(5, "other", "https://abc.yandex-team.ru/services/other")
		check(6, "12345678901234567890", "https://sandbox.yandex-team.ru/resource/12345678901234567890")
		check(7, "007", "https://sandbox.yandex-team.ru/resource/007")
		check(
			8,
			"sec-ABCDEFGHIJKLMNOPQRSTUVWXYZ#a b",
			"https://yav.yandex-team.ru/secret/sec-ABCDEFGHIJKLMNOPQRSTUVWXYZ#a%20b"
		)
		vim.b.gf = { tenant = "arcadia" }
		check(2, "ci", "https://a.yandex-team.ru/services/demo")
	end)
	it("opens the selected ABC role term", function()
		local path = f.write(
			root,
			"a.yaml",
			[[arcanum:
  review:
    groups:
      - roles: ["duty, !devtools:reviewer"]
      - roles: developer]]
		)
		f.select(path, 4, "duty")
		check(4, "duty")
		check(4, "!devtools:reviewer", "https://abc.yandex-team.ru/services/devtools/team/roles#review_participants")
		vim.api.nvim_buf_set_lines(0, 0, 0, false, { "service: demo" })
		check(5, "duty", "https://abc.yandex-team.ru/services/demo/team/roles#duty")
		check(6, "developer", "https://abc.yandex-team.ru/services/demo/team/roles#developer")
	end)
	it("opens single-line secret values throughout the document", function()
		local path = f.write(
			root,
			"a.yaml",
			[[ci:
  secret: sec-01cm72hgfzjncwh93xyjx51m2v
nested:
  tokens: ['sec-01cm72hgfzjncwh93xyjx51m2v', "sec-01cm72hgfzjncwh93xyjx51m2/"]
sec-key: prefix-sec-no # sec-comment
block: >-
  sec-multi
  line
arcanum:
  review:
    groups: [{roles: [sec-01cm72hgfzjncwh93xyjx51m2v]}]
escaped: "sec-a\nb"
short: sec-example
long: sec-01cm72hgfzjncwh93xyjx51m2v0
letter: sec-01cm72hgfzjncwh93xyjx51m2i
upper: SEC-01CM72HGFZJNCWH93XYJX51M2V
]]
		)
		f.select(path, 2, "sec-01cm72hgfzjncwh93xyjx51m2v")
		local base = "https://yav.yandex-team.ru/secret/"
		check(2, "sec-01cm72hgfzjncwh93xyjx51m2v", base .. "sec-01cm72hgfzjncwh93xyjx51m2v")
		check(4, "sec-01cm72hgfzjncwh93xyjx51m2v", base .. "sec-01cm72hgfzjncwh93xyjx51m2v")
		check(4, "sec-01cm72hgfzjncwh93xyjx51m2/")
		check(5, "sec-key")
		check(5, "prefix-sec-no")
		check(5, "sec-comment")
		check(7, "sec-multi")
		check(11, "sec-01cm72hgfzjncwh93xyjx51m2v", base .. "sec-01cm72hgfzjncwh93xyjx51m2v")
		check(12, "sec-a")
		check(13, "sec-example")
		check(14, "sec-01cm72hgfzjncwh93xyjx51m2v0", base .. "sec-01cm72hgfzjncwh93xyjx51m2v0")
		check(15, "sec-01cm72hgfzjncwh93xyjx51m2i", base .. "sec-01cm72hgfzjncwh93xyjx51m2i")
		check(16, "SEC-01CM72HGFZJNCWH93XYJX51M2V")
		local job = f.write(
			root,
			"project/a.yaml",
			"ci:\n  flows:\n    main:\n      jobs:\n        build:\n          task: sec-example"
		)
		f.select(job, 6, "sec-example")
		check(6, "sec-example")
	end)
end)
