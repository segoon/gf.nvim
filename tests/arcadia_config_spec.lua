local f = require("tests.reference")
describe("Arcadia configuration fields", function()
	require("tests.editor")(before_each, after_each)
	local root, build
	before_each(function()
		require("gf").setup()
		root = vim.fs.normalize(vim.fn.tempname())
		build = vim.fs.normalize(vim.fn.tempname())
		f.write(root, ".arcadia.root", "")
	end)
	local template = "devtools/ya/handlers/project/templates/"
	local bootstrap = "infra/idp/mobile-packages/mobile-bootstrap/"
	local plugin = "taxi/tplatform/uservices/plugins/ya-make"
	local cases = {
		{ "t.yaml", "spec: {proto_schema: {path: api/proto}}", "api/proto", "api/proto/" },
		{
			template .. "templates.yaml",
			"templates: [{create: {path: generator}}]",
			"generator",
			template .. "generator/",
		},
		{ template .. "templates.yaml", "templates: [{update: {path: updater}}]", "updater", template .. "updater/" },
		{ "recipe-config.yml", 'context: {main: [{"arcadia://tool/data": out}]}', "tool/data", "tool/data" },
		{ "mod/codegen-module.yaml", plugin .. ": {}", plugin, plugin .. "/" },
		{ "mod/codegen-module.yaml", plugin .. ": {external-includes: [common.inc]}", "common.inc", "common.inc" },
		{ "mod/codegen-module.yaml", plugin .. ": {recurse: [child]}", "child", "mod/child/" },
		{
			"idp.yaml",
			'schema: {properties: {app: {$ref: "#/infra/idp/refs/App"}}}',
			"infra/idp",
			"infra/idp/refs/App.yaml",
		},
		{
			bootstrap .. "idp.yaml",
			"schema: {properties: {arcadia_path: {default: /mobile/, x-format: arcadia-path}}}",
			"/mobile/",
			"mobile/",
		},
		{ "aisuite.yaml", "extends: team/base", "team/base", "ai/artifacts/presets/team/base.yaml" },
		{ "aisuite.yaml", "extends: [team/local.aisuite.yaml]", "team/local", "team/local.aisuite.yaml" },
		{ "aisuite.yaml", "rules: [team/style.mdc]", "team/style", "ai/artifacts/rules/team/style.mdc" },
		{ "aisuite.yaml", "rules: [taxi/team/rules]", "taxi/team", "taxi/team/rules/" },
		{ "aisuite.yaml", "skills: [team/demo]", "team/demo", "ai/artifacts/skills/team/demo/SKILL.md" },
		{ "aisuite.yaml", 'skills: ["team/d*"]', "team/d", "ai/artifacts/skills/team/demo/SKILL.md" },
		{ "aisuite.yaml", "hooks: {aisuite: [{name: demo, path: hooks/core}]}", "hooks/core", "hooks/core/" },
	}
	for i, case in ipairs(cases) do
		it("opens field " .. i .. " of " .. case[1], function()
			local target = case[4]
			f.write(root, target:sub(-1) == "/" and target .. "ya.make" or target, "")
			f.select(f.write(root, case[1], case[2]), 1, case[3])
			f.jump(root .. "/" .. target:gsub("/$", ""))
		end)
	end
	for _, case in ipairs(cases) do
		if case[1] == "aisuite.yaml" then
			it("continues into a registry preset for " .. case[2], function()
				local name = "ai/artifacts/presets/team/start.yaml"
				local src = f.write(root, name, case[2])
				local target = case[4]
				f.write(root, target:sub(-1) == "/" and target .. "ya.make" or target, "")
				f.select(f.write(root, "aisuite.yaml", "extends: team/start"), 1, "team/start")
				f.jump(src)
				f.select(src, 1, case[3])
				f.jump(root .. "/" .. target:gsub("/$", ""))
			end)
		end
	end
	it("uses explicit build context and distinguishes recipe keys from outputs", function()
		local src = f.write(root, "recipe-config.yml", 'context: {main: [{"build://tool/data": output}]}')
		f.select(src, 1, "tool/data")
		f.declines("recipe_config")
		vim.b.gf = { build_root = build }
		f.jump(f.write(build, "tool/data", ""))
		f.select(src, 1, "output")
		f.declines("recipe_config")
	end)
	it("resolves database links from their owning service and MDB entry", function()
		local src = f.write(
			root,
			"authproxy-manager/uplatform/clownductor_service_info.yaml",
			table.concat({
				"service:",
				"  mdb:",
				"    - uplatform_db_name: authproxy_manager__pgaas",
				"      db_type: pgaas",
				"      clusters: [{cluster_name: stable_authproxy_manager}]",
				"aliases:",
				"  - name: other",
				"    mdb: [{db_type: redis, uplatform_db_name: other_db}]",
			}, "\n")
		)
		local system, open, opened, calls = vim.system, vim.ui.open, nil, 0
		local ok, err = pcall(function()
			vim.system = function(args, opts, callback)
				calls = calls + 1
				assert(args[8] == "authproxy-manager")
				assert(args[14] == "stable_authproxy_manager")
				assert(opts.cwd == vim.fs.dirname(src))
				local cluster =
					{ cluster_name = args[14], db_type = "pgaas", folder_id = "folder", mdb_cluster_id = "cluster" }
				callback({
					code = 0,
					stdout = vim.json.encode({
						dependencies = calls == 1
								and { { provider_dependency_attributes = { mdb_cluster = cluster } } }
							or { {}, {} },
					}),
				})
			end
			vim.ui.open = function(url)
				opened = url
				return {}
			end
			f.select(src, 3, "authproxy_manager")
			vim.cmd.normal("gx")
			assert(
				opened
					== "https://idp.yandex-team.ru/applications/techplatform-authproxy-manager/databases/db/authproxy_manager__pgaas?type=pgaas"
			)
			f.select(src, 8, "other_db")
			vim.cmd.normal("gx")
			assert(
				opened == "https://idp.yandex-team.ru/applications/techplatform-other/databases/db/other_db?type=redis"
			)
			assert(calls == 0)
			f.select(src, 5, "stable_authproxy_manager")
			vim.cmd.normal("gx")
			assert(vim.wait(1000, function()
				return opened == "https://yc.yandex-team.ru/folders/folder/managed-postgresql/cluster/cluster/"
			end))
			assert(calls == 1)
			opened = nil
			vim.cmd.normal("gx")
			assert(vim.wait(1000, function()
				return vim.v.errmsg:find("unique MDB cluster", 1, true) ~= nil
			end))
			assert(calls == 2 and opened == nil)
		end)
		vim.system, vim.ui.open = system, open
		assert(ok, err)
	end)
	it("opens the selected URL", function()
		local saved = vim.ui.open
		local ok, err = pcall(function()
			for _, case in ipairs({
				{ "t.yaml", "meta: {service: my-team}", "my-team", "https://abc.yandex-team.ru/services/my-team" },
				{
					"clownductor_service_info.yaml",
					"clownductor_project: 'white_nights'",
					"white_nights",
					"https://uplatform.tplatform.yandex-team.ru/services-catalog/project/white_nights/general",
				},
				{
					"clownductor_service_info.yaml",
					"service: {clownductor_project: 'white_nights'}",
					"white_nights",
					"https://uplatform.tplatform.yandex-team.ru/services-catalog/project/white_nights/general",
				},
				{
					"clownductor_service_info.yaml",
					"aliases: [{clownductor_project: 'white_nights'}]",
					"white_nights",
					"https://uplatform.tplatform.yandex-team.ru/services-catalog/project/white_nights/general",
				},
				{
					"clownductor_service_info.yaml",
					"duty: {abc_slug: my-team}",
					"my-team",
					"https://abc.yandex-team.ru/services/my-team",
				},
				{
					"clownductor_service_info.yaml",
					"service: {duty: {abc_slug: my-team}}",
					"my-team",
					"https://abc.yandex-team.ru/services/my-team",
				},
				{
					"clownductor_service_info.yaml",
					"aliases: [{duty: {abc_slug: my-team}}]",
					"my-team",
					"https://abc.yandex-team.ru/services/my-team",
				},
				{
					"clownductor_service_info.yaml",
					"aliases: [{name: my-team}]",
					"my-team",
					"https://idp.yandex-team.ru/applications/techplatform-my-team",
				},
				{
					"t.yaml",
					'meta: {support_links: [{url: "https://example.com/?q=x#y"}]}',
					"example.com",
					"https://example.com/?q=x#y",
				},
				{
					"t.yaml",
					'meta: {doc_link: {url: "https://example.com/doc"}}',
					"example.com",
					"https://example.com/doc",
				},
				{
					"aisuite.yaml",
					"skills: [skillstore://demo]",
					"skillstore",
					"https://skillstore.yandex-team.ru/skills/demo",
				},
			}) do
				local opened
				vim.ui.open = function(url)
					opened = url
				end
				local src = f.write(root, case[1], case[2])
				vim.cmd.edit({ args = { src }, bang = true })
				f.select(src, 1, case[3])
				vim.cmd.normal("gx")
				assert(opened == case[4], vim.inspect(opened))
			end
		end)
		vim.ui.open = saved
		assert(ok, err)
	end)
	it("leaves unowned fields to counted native gf", function()
		for _, case in ipairs({
			{ "i.yaml", "namespace: target" },
			{ "copy/ai/artifacts/presets/a-team.yaml", "extends: target" },
			{ "ai/artifacts/presets/team/a.yaml", "arcanum: {review: {rules: [ target ]}}" },
			{ "templates.yaml", "templates: [{create: {path: target }}]" },
			{ "aisuite.yaml", "hooks: {aisuite: [{name: target }]}" },
		}) do
			local src = f.write(root, case[1], case[2])
			f.select(src, 1, "target")
			f.write(root, "one/target", "")
			local second = f.write(root, "two/target", "")
			vim.opt_local.path = { root .. "/one", root .. "/two" }
			f.jump(second, nil, nil, "2gf")
		end
	end)
	it("resolves canonical local AI Suite references and declines ambiguous globs", function()
		local rule = f.write(root, "local/style.md", "")
		for _, case in ipairs({
			{ "rules", "file://" .. rule, rule },
			{ "extends", "file://" .. root .. "/local/preset.yaml", f.write(root, "local/preset.yaml", "") },
			{ "skills", "file://" .. root .. "/local/skill", f.write(root, "local/skill/SKILL.md", "") },
		}) do
			local src = f.write(root, "aisuite.yaml", case[1] .. ': ["' .. case[2] .. '"]')
			f.select(src, 1, "file://")
			f.jump(case[3])
			vim.cmd("silent! bwipeout " .. vim.fn.bufnr(src))
		end
		f.write(root, "local/second.md", "")
		local src = f.write(root, "aisuite.yaml", 'rules: ["file://' .. root .. '/local/*.md"]')
		f.select(src, 1, "file://")
		local m = require("gf").matchers().aisuite
		local ctx = require("gf.context")()
		local refs = m.discover(require("gf.range").new(ctx.bufnr, 0, 0, 1, 0))
		assert(#refs == 1 and vim.deep_equal(m.resolve(ctx, refs[1]), {}))
	end)
	it("highlights only the quoted recipe source and reports a resolved missing path", function()
		local src = f.write(root, "recipe-config.yml", 'context: {main: [{"arcadia://missing": output}]}')
		f.select(src, 1, "missing")
		local buf = vim.api.nvim_get_current_buf()
		local refs = require("gf").matchers().recipe_config.discover(require("gf.range").new(buf, 0, 0, 1, 0))
		assert(#refs == 1 and refs[1].range.end_col - refs[1].range.start_col == #"arcadia://missing")
		local pos = vim.api.nvim_win_get_cursor(0)
		vim.cmd.normal("gf")
		assert(
			vim.v.errmsg:find(root .. "/missing", 1, true)
				and f.at(src)
				and vim.deep_equal(pos, vim.api.nvim_win_get_cursor(0))
		)
	end)
	it("declines invalid identifiers and reports a missing native hook directory", function()
		local src =
			f.write(root, "ai/artifacts/presets/start.yaml", "hooks: {aisuite: [{name: demo, path: missing/dir}]}")
		f.select(src, 1, "missing/dir")
		vim.cmd.normal("gf")
		assert(f.at(src) and vim.v.errmsg:find(root .. "/missing/dir", 1, true))
		f.select(f.write(root, "t.yaml", "meta: {service: 'not a slug'}"), 1, "not a slug")
		local query = require("gf.range").new(vim.api.nvim_get_current_buf(), 0, 0, 1, 0)
		assert(#require("gf").matchers().tasklet.discover(query) == 0)
	end)
	it("prefers registry rules even when a checkout path shares the name", function()
		local registry = f.write(root, "ai/artifacts/rules/team/style.md", "")
		f.write(root, "team/style.md", "")
		f.select(f.write(root, "aisuite.yaml", "rules: [team/style.md]"), 1, "team/style")
		f.jump(registry)
	end)
	it("gives IDP exclusive ownership of registry fragments", function()
		local src = f.write(root, "idp.yaml", 'schema: {properties: {app: {$ref: "#/infra/idp/refs/App"}}}')
		f.select(src, 1, "infra/idp")
		local q = require("gf.range").new(vim.api.nvim_get_current_buf(), 0, 0, 1, 0)
		assert(#require("gf.matchers.jsonschema_ref").discover(q) == 0)
		assert(#require("gf.matchers.arcadia.idp").discover(q) == 1)
	end)
	it("discovers AI Suite glob spans without probing targets", function()
		local src = f.write(root, "aisuite.yaml", 'skills: ["team/*"]')
		f.select(src, 1, "team/")
		local q = require("gf.range").new(vim.api.nvim_get_current_buf(), 0, 0, 1, 0)
		local discover = require("gf.matchers.arcadia.aisuite").discover
		local original = vim.uv.fs_stat
		vim.uv.fs_stat = function(path, ...)
			assert(not vim.startswith(path, root .. "/ai/"), "discovery probed an artifact")
			return original(path, ...)
		end
		local ok, refs = pcall(discover, q)
		vim.uv.fs_stat = original
		assert(ok and #refs == 1, vim.inspect(refs))
	end)
	it("preserves ordinary IDP JSON pointers", function()
		local src = f.write(root, "idp.yaml", 'schema: {properties: {app: {$ref: "#/other"}}}\nother: {}')
		f.select(src, 1, "other")
		vim.cmd.normal("gf")
		assert(vim.api.nvim_win_get_cursor(0)[1] == 2)
	end)
end)
