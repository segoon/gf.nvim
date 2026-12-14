local M = {}
local api = vim.api
local validate = require("gf.validate")

---@class gf.Path
---@field path string
---@field line? integer
---@field col? integer
---@field locate? fun(bufnr:integer):gf.Location Exclusive with line and col.

---@alias gf.Location {line:integer,col:integer}|{error:string}|table<unknown,never>

---@class gf.Url
---@field url string

---@class gf.DeferredUrl
---@field resolve_url fun(done:fun(url:string?,err:string?))

---@alias gf.Result gf.Path|gf.Url|gf.DeferredUrl|table<unknown, never>

---@class gf.Registration
---@field extensions? table<string,string> Filename extensions mapped to declared filetypes.
---@field basenames? table<string,string> Exact basenames mapped to declared filetypes.
---@field desc string
---@field name string
---@field filetypes? string[]
---@field discover? gf.Discover
---@field resolve? gf.Resolve
---@field match? string|fun(ctx:gf.Context):gf.Result

---@class gf.Selector
---@field buffer integer
---@field name? string
---@field filetype? string

---@class gf.Options
---@field style? gf.StyleConfig
---@field missing_parsers? gf.MissingParsers
---@field filetypes? string[]

---@class gf.Matcher
---@field extensions? table<string,string> Filename extensions mapped to declared filetypes.
---@field basenames? table<string,string> Exact basenames mapped to declared filetypes.
---@field desc string
---@field filetypes string[]
---@field discover? gf.Discover
---@field resolve? gf.Resolve
---@field match? string|fun(ctx:gf.Context):gf.Result

---@type table<string,gf.Matcher>
local providers = {}
local order = {}
local explicit_providers, explicit_order = {}, {}
local refresh
local selectors = {}
local enabled_types
local active = {}
local ownership = {}
local group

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
		if s.name and providers[s.name] then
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
	local basename = vim.fs.basename(api.nvim_buf_get_name(buf))
	local extension = basename:match("%.([^.]+)$")
	local allow = vim.tbl_contains(enabled_types, "*") or vim.tbl_contains(enabled_types, ft)
	if allow and add_type(ft) and labels then
		table.insert(labels, ft)
	end
	for _, name in ipairs(order) do
		local aliases = providers[name].basenames
		local extensions = providers[name].extensions
		local alias = (aliases and aliases[basename]) or (extensions and extensions[extension])
		if alias and (allow or vim.tbl_contains(enabled_types, alias)) then
			add(name)
			if labels and not vim.tbl_contains(labels, alias) then
				table.insert(labels, alias)
			end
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
			if s.name and providers[s.name] then
				table.insert(labels, "name=" .. s.name)
			end
		end
	end
	return result, explicit
end

---@class gf.HealthMatcher
---@field name string
---@field filetypes string[]
---@field module? string
---@field loaded? boolean

---@class gf.HealthSnapshot
---@field buffers {bufnr:integer, labels:string[]}[]
---@field matchers gf.HealthMatcher[]
---@field filetypes string[]

---A detached view for :checkhealth. Inspecting a provider must not load it.
---@private
---@return gf.HealthSnapshot
function M._health_snapshot()
	refresh()
	local filetypes
	if not enabled_types then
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

local keys = { file = "gf", tag = "<C-]>", link = "gx" }

---@param buf integer
---@param key string
---@param prior table?
local function restore(buf, key, prior)
	vim.keymap.del("n", key, { buffer = buf })
	if prior then
		api.nvim_buf_call(buf, function()
			vim.fn.mapset("n", false, prior)
		end)
	end
end

---@param ctx gf.Context
---@param key string
local function fallback(ctx, key)
	local state = (ownership[ctx.bufnr] or {})[key]
	local count = ctx.count > 0 and tostring(ctx.count) or ""
	local command = count .. vim.keycode(key)
	if not state then
		vim.cmd.normal({ command, bang = true })
		return
	end
	restore(ctx.bufnr, key, state.prior)
	local ok, err = pcall(vim.cmd.normal, { command })
	if api.nvim_buf_is_valid(ctx.bufnr) and (ownership[ctx.bufnr] or {})[key] == state then
		vim.keymap.set("n", key, state.callback, { buffer = ctx.bufnr, desc = "Follow project reference" })
	end
	if not ok then
		error(err, 0)
	end
end

---@param kind gf.Kind
function M.follow(kind)
	require("gf.parsers").begin()
	refresh()
	local ctx = require("gf.context")()
	local ranges = require("gf.range")
	local row, col = ctx.line - 1, ctx.col - 1
	local query = ranges.new(ctx.bufnr, row, col, row, col + 1)
	local selected
	for _, name in ipairs(active[ctx.bufnr] or {}) do
		local provider = providers[name]
		local result, invoked, tagname
		if provider.discover then
			for _, ref in ipairs(provider.discover(query)) do
				if ranges.contains(ref.range, row, col) and ref.range.buf == ctx.bufnr then
					selected = selected or ref.kind
					if kind ~= selected then
						return fallback(ctx, keys[kind])
					end
					if ref.kind == selected then
						invoked = true
						if kind == "tag" then
							local span = ref.range
							tagname = table.concat(
								api.nvim_buf_get_text(
									span.buf,
									span.start_row,
									span.start_col,
									span.end_row,
									span.end_col,
									{}
								),
								" "
							)
						end
						result = provider.resolve(ctx, ref)
						break
					end
				end
			end
		elseif kind == "file" and not selected then
			local callback = provider.match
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
			invoked = true
			result = callback(ctx)
		end
		if invoked and require("gf.navigation").follow(name, result) then
			if
				kind == "tag"
				and (
					api.nvim_win_get_buf(ctx.winid) ~= ctx.bufnr
					or not vim.deep_equal(api.nvim_win_get_cursor(ctx.winid), { ctx.line, col })
				)
			then
				vim.fn.settagstack(
					ctx.winid,
					{ items = { { tagname = tagname, from = { ctx.bufnr, ctx.line, ctx.col, 0 } } } },
					"t"
				)
			end
			return
		end
	end
	fallback(ctx, keys[kind])
end

function M.gf()
	M.follow("file")
end

---@param buf integer
local function reconcile(buf)
	if not enabled_types or not api.nvim_buf_is_loaded(buf) then
		return
	end
	local list, explicit = resolve(buf)
	if not vim.deep_equal(list, active[buf]) then
		require("gf.decorations").clear(buf)
		require("gf.decorations").schedule()
	end
	active[buf] = list
	local states = ownership[buf] or {}
	ownership[buf] = states
	local mappings = {}
	for _, map in ipairs(api.nvim_buf_get_keymap(buf, "n")) do
		mappings[vim.keycode(map.lhs)] = map
	end
	for kind, key in pairs(keys) do
		local state, current = states[key], mappings[vim.keycode(key)]
		if state then
			if #list == 0 or (state.prior and not explicit) then
				if current and current.callback == state.callback then
					restore(buf, key, state.prior)
				end
				states[key] = nil
			end
		elseif #list > 0 and (not current or explicit) then
			local callback = function()
				M.follow(kind)
			end
			vim.keymap.set("n", key, callback, { buffer = buf, desc = "Follow project reference" })
			states[key] = { callback = callback, prior = current }
		end
	end
end

local function reconcile_all()
	if enabled_types then
		for _, buf in ipairs(api.nvim_list_bufs()) do
			require("gf.decorations").clear(buf)
			reconcile(buf)
		end
		require("gf.decorations").schedule()
	end
end

local last_rtp, last_packpath
local scheduled = false

local function schedule_refresh()
	if scheduled then
		return
	end
	scheduled = true
	vim.schedule(function()
		scheduled = false
		refresh()
	end)
end

refresh = function()
	local rtp, packpath = vim.o.runtimepath, vim.o.packpath
	if rtp == last_rtp and packpath == last_packpath then
		return
	end
	if not last_rtp then
		local observer = api.nvim_create_augroup("gf_discovery", {})
		api.nvim_create_autocmd("OptionSet", {
			group = observer,
			pattern = { "runtimepath", "packpath" },
			callback = schedule_refresh,
		})
		api.nvim_create_autocmd("VimEnter", { group = observer, once = true, callback = schedule_refresh })
	end
	last_rtp, last_packpath = rtp, packpath
	local discovered, names = require("gf.discovery").scan()
	for _, name in ipairs(explicit_order) do
		if not discovered[name] then
			names[#names + 1] = name
		end
		discovered[name] = explicit_providers[name]
	end
	providers, order = discovered, names
	reconcile_all()
end

---@param spec gf.Registration
function M.register_matcher(spec)
	local op = "register_matcher"
	validate.options(op, spec, {
		name = true,
		desc = true,
		filetypes = true,
		basenames = true,
		extensions = true,
		discover = true,
		resolve = true,
		match = true,
	})
	if not validate.text(spec.name) then
		validate.fail(op, "name", spec.name, "Supply a stable matcher name.")
	end
	local registration = validate.provider(op, spec)
	refresh()
	if not explicit_providers[spec.name] then
		table.insert(explicit_order, spec.name)
	end
	explicit_providers[spec.name] = registration
	if not providers[spec.name] then
		order[#order + 1] = spec.name
	end
	providers[spec.name] = registration
	reconcile_all()
end

---@param op string
---@param buf integer
---@return integer
local function buffer_number(op, buf)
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
	return buf
end

---@class gf.MatcherQuery
---@field filetypes? string[]
---@field buffer? integer

---Return registered matchers selected by declaration and buffer activation.
---@param opts? gf.MatcherQuery
---@return table<string,gf.Matcher>
function M.matchers(opts)
	refresh()
	if opts == nil then
		opts = {}
	end
	validate.options("matchers", opts, { buffer = true, filetypes = true })
	local types
	if opts.filetypes ~= nil then
		types = validate.filetypes("matchers", opts.filetypes)
	end
	local names = order
	if opts.buffer ~= nil then
		local buf = buffer_number("matchers", opts.buffer)
		names = api.nvim_buf_is_loaded(buf) and active[buf] or {}
	end
	local result = {}
	for _, name in ipairs(names) do
		local provider = providers[name]
		if
			not types
			or vim.iter(types):any(function(ft)
				return vim.tbl_contains(provider.filetypes, ft) or vim.tbl_contains(provider.filetypes, "*")
			end)
		then
			result[name] = {
				desc = provider.desc,
				filetypes = vim.list_slice(provider.filetypes),
				basenames = vim.deepcopy(provider.basenames),
				extensions = vim.deepcopy(provider.extensions),
				match = provider.match,
				discover = provider.discover,
				resolve = provider.resolve,
			}
		end
	end
	return result
end

---@param op string
---@param opts gf.Selector
---@param enable boolean
local function select_matcher(op, opts, enable)
	refresh()
	validate.options(op, opts, { buffer = true, name = true, filetype = true })
	local buf = buffer_number(op, opts.buffer)
	if (opts.name == nil) == (opts.filetype == nil) then
		validate.fail(op, "selector", opts, "Pass exactly one of name or filetype.")
	end
	local selected = selectors[buf] or {}
	if opts.name ~= nil and not (validate.text(opts.name) and providers[opts.name]) then
		local dormant = not enable and vim.iter(selected):any(function(s)
			return s.name == opts.name
		end)
		if not dormant then
			validate.fail(op, "name", opts.name, "Register this matcher first.")
		end
	end
	if opts.filetype ~= nil and not validate.text(opts.filetype) then
		validate.fail(op, "filetype", opts.filetype, "Supply a nonempty filetype name.")
	end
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

---@param opts gf.Selector
function M.enable_matcher(opts)
	select_matcher("enable_matcher", opts, true)
end

---@param opts gf.Selector
function M.disable_matcher(opts)
	select_matcher("disable_matcher", opts, false)
end

---@param opts? gf.Options
function M.setup(opts)
	if opts == nil then
		opts = {}
	end
	validate.options("setup", opts, { filetypes = true, missing_parsers = true, style = true })
	local decorations = require("gf.decorations")
	local types = validate.filetypes("setup", opts.filetypes)
	local parsers = require("gf.parsers")
	parsers.validate(opts.missing_parsers)
	local settings = decorations.configure(opts.style)
	parsers.setup(opts.missing_parsers)
	refresh()
	enabled_types = types
	decorations.setup(settings, function(query)
		local refs = {}
		for _, name in ipairs(active[query.buf] or {}) do
			local provider = providers[name]
			if provider.discover then
				vim.list_extend(refs, provider.discover(query))
			end
		end
		return refs
	end)
	if not group then
		group = api.nvim_create_augroup("gf_activation", {})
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
