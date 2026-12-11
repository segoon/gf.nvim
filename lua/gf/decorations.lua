local api = vim.api
local ranges = require("gf.range")
local validate = require("gf.validate")
local M = {}
local ns = api.nvim_create_namespace("gf.references")
local options, discover
local cache = {}
local scheduled = false

---@class gf.VirtualTextStyle
---@field text? string
---@field highlight? vim.api.keyset.highlight|false

---@class gf.ReferenceStyle
---@field highlight? vim.api.keyset.highlight|false
---@field virtual_text? gf.VirtualTextStyle|boolean

---@alias gf.StyleConfig table<gf.Kind|"all", gf.ReferenceStyle>

---@class gf.ResolvedStyle
---@field span? string
---@field suffix? string
---@field hint? string

---@alias gf.Decorations table<gf.Kind,gf.ResolvedStyle>

local symbols = { file = " 🗎", tag = " ⌖", link = " ↗" }
local validation_ns = api.nvim_create_namespace("gf.style.validation")

---@param path string
---@param value vim.api.keyset.highlight|false|nil
local function check_highlight(path, value)
	if value == nil or value == false then
		return
	end
	local ok, err = pcall(api.nvim_set_hl, validation_ns, "GfStyleCheck", value)
	if not ok then
		validate.fail(path, "highlight", value, tostring(err))
	end
end

---@param override any
---@param default any
---@return any
local function inherit(override, default)
	if override == nil then
		return default
	end
	return override
end

---@param style gf.StyleConfig?
---@return gf.Decorations?
function M.configure(style)
	if style == nil then
		return
	end
	validate.options("setup.style", style, { all = true, file = true, tag = true, link = true })
	for kind, branch in pairs(style) do
		local path = "setup.style." .. kind
		validate.options(path, branch, { highlight = true, virtual_text = true })
		check_highlight(path, branch.highlight)
		local vt = branch.virtual_text
		if vt ~= nil and type(vt) ~= "boolean" then
			path = path .. ".virtual_text"
			validate.options(path, vt, { text = true, highlight = true })
			if vt.text ~= nil and (type(vt.text) ~= "string" or vt.text:find("[%c]")) then
				validate.fail(path, "text", vt.text, "Use a single-line suffix.")
			end
			check_highlight(path, vt.highlight)
		end
	end

	local all, resolved = style.all or {}, {}
	local shared = type(all.virtual_text) == "table" and all.virtual_text or {}
	for kind, symbol in pairs(symbols) do
		local branch = style[kind] or {}
		local group = "GfReference" .. kind:gsub("^%l", string.upper)
		local span = inherit(branch.highlight, all.highlight)
		local effective = {}
		if span then
			api.nvim_set_hl(0, group, span)
			effective.span = group
		end
		if inherit(branch.virtual_text, all.virtual_text) then
			local vt = type(branch.virtual_text) == "table" and branch.virtual_text or {}
			effective.suffix = vt.text or shared.text or symbol
			local hint = inherit(vt.highlight, shared.highlight)
			if hint == nil then
				effective.hint = "GfReferenceHint"
			elseif hint then
				effective.hint = group .. "Hint"
				api.nvim_set_hl(0, effective.hint, hint)
			end
		end
		if effective.span or (effective.suffix and effective.suffix ~= "") then
			resolved[kind] = effective
		end
	end
	if next(resolved) then
		return resolved
	end
end

---@param buf integer
function M.clear(buf)
	if cache[buf] and api.nvim_buf_is_loaded(buf) then
		api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	end
	cache[buf] = nil
end

---@param state table
---@param ref gf.Reference
local function render(state, ref)
	local style = options[ref.kind]
	if not style then
		return
	end
	local span = ref.range
	local id = table.concat({ span.start_row, span.start_col, span.end_row, span.end_col }, ",")
	if state.spans[id] then
		return
	end
	state.spans[id] = true
	if style.span then
		api.nvim_buf_set_extmark(span.buf, ns, span.start_row, span.start_col, {
			end_row = span.end_row,
			end_col = span.end_col,
			hl_group = style.span,
			priority = 100,
		})
	end
	local suffix = style.suffix
	if suffix and suffix ~= "" then
		api.nvim_buf_set_extmark(
			span.buf,
			ns,
			span.end_row,
			span.end_col,
			{ virt_text = { { suffix, style.hint } }, virt_text_pos = "inline" }
		)
	end
end

---@param buf integer
---@param first integer
---@param last integer Exclusive.
local function viewport(buf, first, last)
	local tick = api.nvim_buf_get_changedtick(buf)
	local state = cache[buf]
	if not state or state.tick ~= tick then
		M.clear(buf)
		state = { tick = tick, rows = {}, spans = {} }
		cache[buf] = state
	end
	local row = first
	while row < last do
		if state.rows[row] then
			row = row + 1
		else
			local start = row
			repeat
				state.rows[row] = true
				row = row + 1
			until row >= last or state.rows[row]
			for _, ref in ipairs(require("gf.parsers").preview(discover, ranges.new(buf, start, 0, row, 0))) do
				render(state, ref)
			end
		end
	end
end

function M.schedule()
	if not options or scheduled then
		return
	end
	scheduled = true
	vim.schedule(function()
		scheduled = false
		if not options then
			return
		end
		for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
			local info = vim.fn.getwininfo(win)[1]
			if info then
				local count = api.nvim_buf_line_count(info.bufnr)
				viewport(info.bufnr, math.max(0, info.topline - 1 - 4), math.min(count, info.botline + 4))
			end
		end
	end)
end

---@param settings gf.Decorations?
---@param callback gf.Discover
function M.setup(settings, callback)
	for buf in pairs(cache) do
		M.clear(buf)
	end
	options, discover = settings, callback
	local group = api.nvim_create_augroup("gf_decorations", {})
	if not options then
		return
	end
	api.nvim_set_hl(0, "GfReferenceHint", { link = "Comment", default = true })
	api.nvim_create_autocmd({
		"BufWinEnter",
		"WinScrolled",
		"WinResized",
		"TextChanged",
		"TextChangedI",
		"TabEnter",
		"VimResized",
		"CursorMoved",
	}, {
		group = group,
		callback = M.schedule,
	})
	api.nvim_create_autocmd({ "BufUnload", "BufWipeout" }, {
		group = group,
		callback = function(ev)
			M.clear(ev.buf)
		end,
	})
	M.schedule()
end

return M
