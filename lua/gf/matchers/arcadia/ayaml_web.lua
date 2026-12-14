local yaml = require("gf.formats.json_yaml")
local ayaml = require("gf.formats.ayaml")
local ranges = require("gf.range")

---@param value string
---@return string
local function component(value)
	return (value:gsub("[^A-Za-z0-9._~-]", function(byte)
		return ("%%%02X"):format(byte:byte())
	end))
end

---@param selection gf.ScalarSelection
---@param buf integer
---@return string?
local function service(selection, buf)
	local name = yaml.scalar(yaml.lookup(selection.root, "service", buf), buf)
	return name and name:match("^%S+$") and component(name)
end

---@param s gf.ScalarSelection
---@param buf integer
---@param filename string
---@return string?
local function ci_url(s, buf, filename)
	local action = ayaml.is(s.path, "ci/actions/*")
	if not (action or ayaml.is(s.path, "ci")) then
		return
	end
	local name = service(s, buf)
	if not name then
		return
	end
	local base = "https://a.yandex-team.ru/services/" .. name
	if not action then
		return base
	end
	local root = (vim.b[buf].gf or {}).source_root or vim.fs.root(filename, ".arcadia.root")
	local parent = vim.fs.dirname(filename)
	local dir = root and (vim.fs.normalize(root) == parent and "" or vim.fs.relpath(root, parent))
	if dir then
		return base .. "/ci/actions/launches?dir=" .. dir:gsub("[^/]+", component) .. "&id=" .. component(s.value)
	end
end

---@class gf.AyamlWebReference: gf.Reference
---@field url string

---@param refs gf.AyamlWebReference[]
---@param query gf.Range
---@param s gf.ScalarSelection
---@param span gf.Range
local function roles(refs, query, s, span)
	local path = "arcanum/review/groups/#/roles"
	if not (ayaml.is(s.path, path) or ayaml.is(s.path, path .. "/#")) then
		return
	end
	local lines = vim.api.nvim_buf_get_text(span.buf, span.start_row, span.start_col, span.end_row, span.end_col, {})
	local decoded = vim.split(s.value, ",", { plain = true })
	local term = 1
	for i, line in ipairs(lines) do
		local offset = i == 1 and span.start_col or 0
		local row = span.start_row + i - 1
		for start, finish in line:gmatch("()[^,%s]+()") do
			local text = vim.trim(decoded[term] or ""):gsub("^!", "")
			term = term + 1
			local owner, role = text:match("^([^:%s]+):([^:%s]+)$")
			local name = owner and component(owner) or service(s, span.buf)
			role = role or text:match("^([^:%s]+)$")
			local range = ranges.new(span.buf, row, offset + start - 1, row, offset + finish - 1)
			if name and role and ranges.intersects(query, range) then
				local fragment = role == "reviewer" and "review_participants" or component(role)
				refs[#refs + 1] = {
					kind = "link",
					range = range,
					url = require("gf.formats.arcadia").abc(name) .. "/team/roles#" .. fragment,
				}
			end
		end
	end
end

return {
	desc = "Open Arcanum, ABC and YAV pages from a.yaml",
	filetypes = { "yaml" },
	---@param query gf.Range
	---@return gf.AyamlWebReference[]
	discover = function(query)
		local refs = {}
		local filename = vim.api.nvim_buf_get_name(query.buf)
		if vim.fs.basename(filename) ~= "a.yaml" then
			return refs
		end
		for _, entry in ipairs(yaml.selections_in(query)) do
			local s, span = entry.selection, entry.range
			local url = s.key and ci_url(s, query.buf, filename)
			if not s.key and ayaml.is(s.path, "service") and s.value:match("^[%w][%w_%-]*$") then
				url = require("gf.formats.arcadia").abc(s.value)
			end
			if
				not s.key
				and span.start_row == span.end_row
				and #s.value == 30 -- sec- followed by a 26-character YAV ULID
				and s.value:match("^sec%-[0-7][0-9abcdefghjkmnpqrstvwxyz]+$")
			then
				url = "https://yav.yandex-team.ru/secret/" .. s.value
			end
			if url then
				refs[#refs + 1] = { kind = "link", range = span, url = url }
			elseif not s.key then
				roles(refs, query, s, span)
			end
		end
		return refs
	end,
	---@param _ gf.Context
	---@param ref gf.AyamlWebReference
	---@return gf.Result
	resolve = function(_, ref)
		return { url = ref.url }
	end,
}
