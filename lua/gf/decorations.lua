local api = vim.api
local ranges = require("gf.range")
local validate = require("gf.validate")
local M = {}
local ns = api.nvim_create_namespace("gf.references")
local options, discover
local cache = {}
local scheduled = false

---@class gf.Decorations
---@field underline? boolean
---@field virtual_text? table<gf.Kind,string>|false
---@field sign? string|false

---@param value boolean|gf.Decorations|nil
---@return gf.Decorations?
function M.options(value)
	if value == nil or value == false then
		return
	end
	if value == true then
		return { underline = true }
	end
	validate.options("setup.references", value, { underline = true, virtual_text = true, sign = true })
	if value.underline ~= nil and type(value.underline) ~= "boolean" then
		validate.fail("setup.references", "underline", value.underline, "Use true or false.")
	end
	if value.virtual_text ~= nil and value.virtual_text ~= false then
		validate.options("setup.references.virtual_text", value.virtual_text, { file = true, tag = true, link = true })
		for k, v in pairs(value.virtual_text) do
			if type(v) ~= "string" or v:find("[%c]") then
				validate.fail("setup.references.virtual_text", k, v, "Use a single-line suffix.")
			end
		end
	end
	if value.sign ~= nil and value.sign ~= false then
		if
			type(value.sign) ~= "string"
			or value.sign:find("[%c]")
			or vim.fn.strdisplaywidth(value.sign) < 1
			or vim.fn.strdisplaywidth(value.sign) > 2
		then
			validate.fail("setup.references", "sign", value.sign, "Use a one- or two-cell sign.")
		end
	end
	local result = vim.deepcopy(value)
	result.underline = value.underline ~= false
	return result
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
	local span = ref.range
	local id = table.concat({ span.start_row, span.start_col, span.end_row, span.end_col }, ",")
	if state.spans[id] then
		return
	end
	state.spans[id] = true
	if options.underline then
		api.nvim_buf_set_extmark(span.buf, ns, span.start_row, span.start_col, {
			end_row = span.end_row,
			end_col = span.end_col,
			hl_group = "GfReference",
			priority = 100,
		})
	end
	local suffix = options.virtual_text and options.virtual_text[ref.kind]
	if suffix and suffix ~= "" then
		api.nvim_buf_set_extmark(
			span.buf,
			ns,
			span.end_row,
			span.end_col,
			{ virt_text = { { suffix, "GfReferenceHint" } }, virt_text_pos = "inline" }
		)
	end
	if options.sign and not state.signs[span.start_row] then
		api.nvim_buf_set_extmark(
			span.buf,
			ns,
			span.start_row,
			0,
			{ sign_text = options.sign, sign_hl_group = "GfReferenceHint", priority = 5 }
		)
		state.signs[span.start_row] = true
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
		state = { tick = tick, rows = {}, spans = {}, signs = {} }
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
	api.nvim_set_hl(0, "GfReference", { underline = true, default = true })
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
