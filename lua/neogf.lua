local M = {}
local api = vim.api
local validate = require("neogf.validate")

---@class neogf.Context
---@field bufnr integer
---@field winid integer
---@field count integer

---@class neogf.Registration
---@field name string
---@field filetypes? string[]
---@field match string|fun(ctx:neogf.Context):boolean?

---@class neogf.Selector
---@field buffer integer
---@field name? string
---@field filetype? string

---@class neogf.Options
---@field filetypes? string[]
---@field matchers? (fun():boolean?)[]

local providers = { ya_make = { filetypes = { "yamake" }, match = "neogf.ya_make" } }
local order = { "ya_make", "cmake", "schema_ref", "makefile", "typescript" }
providers.cmake = { filetypes = { "cmake" }, match = "neogf.cmake" }
providers.schema_ref = { filetypes = { "json", "yaml" }, match = "neogf.schema_ref" }
providers.makefile = { filetypes = { "make" }, match = "neogf.makefile" }
providers.typescript = { filetypes = { "typescript", "typescriptreact" }, match = "neogf.typescript" }
local selectors = {}
local enabled_types, legacy
local active = {}
local ownership = {}
local group
local previous_global

---@param buf integer
---@param labels? string[] Automatic groups first, followed by explicit selections.
---@return string[], boolean
local function resolve(buf, labels)
	local result, seen = {}, {}
	local function add(name)
		if not seen[name] then
			result[#result + 1] = name
			seen[name] = true
		end
	end
	local function add_type(ft)
		local matched = false
		for _, name in ipairs(order) do
			if vim.tbl_contains(providers[name].filetypes, ft) then
				add(name)
				matched = true
			end
		end
		return matched
	end
	local selected = selectors[buf] or {}
	local use_wild = false
	local explicit_groups = labels and {}
	for _, s in ipairs(selected) do
		if s.name then
			add(s.name)
		end
	end
	for _, s in ipairs(selected) do
		if s.filetype then
			if s.filetype ~= "*" and add_type(s.filetype) and explicit_groups then
				table.insert(explicit_groups, s.filetype)
			end
			use_wild = true
		end
	end
	local explicit = #result > 0
	local ft = vim.bo[buf].filetype
	local module_file = vim.fs.basename(api.nvim_buf_get_name(buf)) == "ya.make"
	local allow = vim.tbl_contains(enabled_types, "*") or vim.tbl_contains(enabled_types, ft)
	if allow and add_type(ft) and labels then
		table.insert(labels, ft)
	end
	if
		module_file
		and (allow or vim.tbl_contains(enabled_types, "yamake"))
		and vim.tbl_contains(providers.ya_make.filetypes, "yamake")
	then
		add("ya_make")
		if labels and not vim.tbl_contains(labels, "yamake") then
			table.insert(labels, "yamake")
		end
	end
	if labels then
		for _, name in ipairs(explicit_groups) do
			if not vim.tbl_contains(labels, name) then
				table.insert(labels, name)
			end
		end
	end
	if allow or use_wild then
		local wildcard_matched = add_type("*")
		explicit = explicit or (use_wild and wildcard_matched)
		if labels and wildcard_matched and not vim.tbl_contains(labels, "*") then
			table.insert(labels, "*")
		end
	end
	if labels then
		for _, s in ipairs(selected) do
			if s.name then
				table.insert(labels, "name=" .. s.name)
			end
		end
	end
	return result, explicit
end

---@class neogf.HealthMatcher
---@field name string
---@field filetypes string[]
---@field module? string
---@field loaded? boolean

---@class neogf.HealthSnapshot
---@field buffers {bufnr:integer, labels:string[]}[]
---@field matchers neogf.HealthMatcher[]
---@field filetypes string[]

---A detached view for :checkhealth. Inspecting a provider must not load it.
---@private
---@return neogf.HealthSnapshot
function M._health_snapshot()
	local filetypes
	if legacy then
		filetypes = { "legacy mode" }
	elseif not enabled_types then
		filetypes = { "setup pending" }
	elseif vim.tbl_contains(enabled_types, "*") then
		filetypes = { "*" }
	else
		filetypes = vim.list_slice(enabled_types)
	end
	local matchers = {}
	for _, name in ipairs(order) do
		local provider = providers[name]
		local row = { name = name, filetypes = vim.list_slice(provider.filetypes) }
		if type(provider.match) == "string" then
			row.module = provider.match
			row.loaded = not not package.loaded[provider.match]
		end
		matchers[#matchers + 1] = row
	end
	local buffers = {}
	for buf, names in pairs(active) do
		if #names > 0 and api.nvim_buf_is_loaded(buf) then
			local labels = {}
			resolve(buf, labels)
			table.insert(buffers, { bufnr = buf, labels = labels })
		end
	end
	table.sort(buffers, function(a, b)
		return a.bufnr < b.bufnr
	end)
	return { matchers = matchers, filetypes = filetypes, buffers = buffers }
end

---Follow the reference at the cursor with the effective matcher sequence.
function M.gf()
	local ctx = { bufnr = api.nvim_get_current_buf(), winid = api.nvim_get_current_win(), count = vim.v.count }
	if legacy then
		for _, callback in ipairs(legacy) do
			if callback() then
				return
			end
		end
	else
		for _, name in ipairs(active[ctx.bufnr] or {}) do
			local callback = providers[name].match
			if type(callback) == "string" then
				local ok, loaded = pcall(require, callback)
				if not ok or type(loaded) ~= "function" then
					validate.fail(
						"gf",
						name,
						callback,
						"Use a module exporting a matcher function. " .. tostring(loaded)
					)
				end
				callback = loaded
			end
			if callback(ctx) then
				return
			end
		end
	end
	vim.cmd("normal! " .. (ctx.count > 0 and tostring(ctx.count) or "") .. "gf")
end

---@param buf integer
local function reconcile(buf)
	if not enabled_types or not api.nvim_buf_is_loaded(buf) then
		return
	end
	local list, explicit = {}, false
	if not legacy then
		list, explicit = resolve(buf)
	end
	active[buf] = list
	local state = ownership[buf]
	if #list == 0 and not state then
		return
	end
	local current
	for _, map in ipairs(api.nvim_buf_get_keymap(buf, "n")) do
		if map.lhs == "gf" then
			current = map
			break
		end
	end
	if state and current and current.callback == state.callback then
		if #list > 0 and (not state.prior or explicit) then
			return
		end
		vim.keymap.del("n", "gf", { buffer = buf })
		if state.prior then
			api.nvim_buf_call(buf, function()
				vim.fn.mapset("n", false, state.prior)
			end)
		end
		ownership[buf] = nil
		return
	end
	if state then
		-- A later user mapping or unmap takes precedence for this activation.
		if #list == 0 then
			ownership[buf] = nil
		end
		return
	end
	if #list > 0 and (not current or explicit) then
		local callback = function()
			M.gf()
		end
		vim.keymap.set("n", "gf", callback, { buffer = buf, desc = "Follow project reference" })
		ownership[buf] = { callback = callback, prior = current }
	end
end

local function reconcile_all()
	if enabled_types then
		for _, buf in ipairs(api.nvim_list_bufs()) do
			reconcile(buf)
		end
	end
end

---@param spec neogf.Registration
function M.register_matcher(spec)
	local op = "register_matcher"
	validate.options(op, spec, { name = true, filetypes = true, match = true })
	if not validate.text(spec.name) then
		validate.fail(op, "name", spec.name, "Supply a stable matcher name.")
	end
	if type(spec.match) ~= "function" and not validate.text(spec.match) then
		validate.fail(op, "match", spec.match, "Pass a callback or Lua module name.")
	end
	local registration = { filetypes = validate.filetypes(op, spec.filetypes), match = spec.match }
	if not providers[spec.name] then
		order[#order + 1] = spec.name
	end
	providers[spec.name] = registration
	reconcile_all()
end

---@param op string
---@param opts neogf.Selector
---@param enable boolean
local function select_matcher(op, opts, enable)
	validate.options(op, opts, { buffer = true, name = true, filetype = true })
	local buf = opts.buffer
	if
		type(buf) ~= "number"
		or buf < 0
		or buf ~= math.floor(buf)
		or buf > 2147483647
		or not api.nvim_buf_is_valid(buf)
	then
		validate.fail(op, "buffer", buf, "Pass a valid buffer number or 0 for the current buffer.")
	end
	if buf == 0 then
		buf = api.nvim_get_current_buf()
	end
	if (opts.name == nil) == (opts.filetype == nil) then
		validate.fail(op, "selector", opts, "Pass exactly one of name or filetype.")
	end
	if opts.name ~= nil and (not validate.text(opts.name) or not providers[opts.name]) then
		validate.fail(op, "name", opts.name, "Register this matcher first.")
	end
	if opts.filetype ~= nil and not validate.text(opts.filetype) then
		validate.fail(op, "filetype", opts.filetype, "Supply a nonempty filetype name.")
	end
	local selected = selectors[buf] or {}
	for i, s in ipairs(selected) do
		if s.name == opts.name and s.filetype == opts.filetype then
			if not enable then
				table.remove(selected, i)
			end
			reconcile(buf)
			return
		end
	end
	if enable then
		selected[#selected + 1] = { name = opts.name, filetype = opts.filetype }
		selectors[buf] = selected
	end
	reconcile(buf)
end

---@param opts neogf.Selector
function M.enable_matcher(opts)
	select_matcher("enable_matcher", opts, true)
end

---@param opts neogf.Selector
function M.disable_matcher(opts)
	select_matcher("disable_matcher", opts, false)
end

---@param opts? neogf.Options
function M.setup(opts)
	if opts == nil then
		opts = {}
	end
	validate.options("setup", opts, { filetypes = true, matchers = true })
	local types = validate.filetypes("setup", opts.filetypes)
	local callbacks = opts.matchers
	if callbacks ~= nil then
		if type(callbacks) ~= "table" or not vim.islist(callbacks) then
			validate.fail("setup", "matchers", callbacks, "Pass an ordered list of callbacks.")
		end
		for _, callback in ipairs(callbacks) do
			if type(callback) ~= "function" then
				validate.fail("setup", "matchers", callback, "Use a callback function.")
			end
		end
		callbacks = vim.list_slice(callbacks)
	end
	if callbacks and not legacy then
		for _, map in ipairs(api.nvim_get_keymap("n")) do
			if map.lhs == "gf" then
				previous_global = map
				break
			end
		end
		vim.keymap.set("n", "gf", M.gf, { desc = "Open file under cursor" })
	elseif legacy and not callbacks then
		for _, map in ipairs(api.nvim_get_keymap("n")) do
			if map.lhs == "gf" and map.callback == M.gf then
				vim.keymap.del("n", "gf")
				if previous_global then
					vim.fn.mapset("n", false, previous_global)
				end
				break
			end
		end
	end
	if not callbacks then
		previous_global = nil
	end
	legacy, enabled_types = callbacks, types
	if not group then
		group = api.nvim_create_augroup("neogf_activation", {})
		api.nvim_create_autocmd({ "BufNew", "BufEnter", "BufReadPost", "BufNewFile", "BufFilePost", "FileType" }, {
			group = group,
			callback = function(ev)
				reconcile(ev.buf)
			end,
		})
		api.nvim_create_autocmd("BufWipeout", {
			group = group,
			callback = function(ev)
				selectors[ev.buf], active[ev.buf], ownership[ev.buf] = nil, nil, nil
			end,
		})
	end
	reconcile_all()
end

return M
