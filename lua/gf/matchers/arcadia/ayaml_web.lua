local yaml = require("gf.formats.json_yaml")
local ayaml = require("gf.formats.ayaml")
local ranges = require("gf.range")

local arcadia = require("gf.formats.arcadia")
local component = arcadia.component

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
	local release = ayaml.is(s.path, "ci/releases/*")
	if not (release or action or ayaml.is(s.path, "ci")) then
		return
	end
	local name = service(s, buf)
	if not name then
		return
	end
	local base = "https://a.yandex-team.ru/services/" .. name
	local tenant = (vim.b[buf].gf or {}).tenant
	local query = type(tenant) == "string" and tenant ~= "" and tenant ~= "arcadia" and ("tenant=" .. component(tenant))
	if not (action or release) then
		return base .. (query and "?" .. query or "")
	end
	local root = (vim.b[buf].gf or {}).source_root or vim.fs.root(filename, ".arcadia.root")
	local parent = vim.fs.dirname(filename)
	local dir = root and (vim.fs.normalize(root) == parent and "" or vim.fs.relpath(root, parent))
	if dir then
		local route = release and "/ci/releases/timeline" or "/ci/actions/launches"
		return base
			.. route
			.. "?dir="
			.. dir:gsub("[^/]+", component)
			.. "&id="
			.. component(s.value)
			.. (query and "&" .. query or "")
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

---@param s gf.ScalarSelection
---@return string?
local function resource(s)
	local p = s.path
	local field, parent = p[#p], p[#p - 1]
	if
		not s.key
		and s.value:match("^%d+$")
		and (
			(field == "container_resource" and parent == "sandbox")
			or field == "porto_layers"
			or (parent == "porto_layers" and type(field) == "number")
		)
	then
		return "https://sandbox.yandex-team.ru/resource/" .. s.value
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
			local url = s.key and ci_url(s, query.buf, filename) or resource(s)
			if
				not s.key
				and s.path[#s.path] == "service"
				and not ayaml.is(s.path, "ci/includes/service")
				and s.value:match("^[%w][%w_%-]*$")
			then
				url = require("gf.formats.arcadia").abc(s.value)
			end
			if not s.key and span.start_row == span.end_row then
				local path = s.path
				if
					path[#path - 1] == "tasklet"
					and path[#path] == "account_name"
					and s.value:match("^/root/[^/%s][^%s]*$")
					and not s.value:find("${", 1, true)
				then
					url = "https://a.yandex-team.ru/tasklets/configuration?resource=account&name=" .. component(s.value)
				end
				local id, suffix = s.value:match("^(sec%-[%w_]+)(.*)$")
				if id and #id >= 30 and (suffix == "" or suffix:sub(1, 1) == "#") then
					url = "https://yav.yandex-team.ru/secret/"
						.. id
						.. (suffix == "" and "" or "#" .. component(suffix:sub(2)))
				end
			end
			if url then
				refs[#refs + 1] = { kind = "link", range = span, url = url }
			elseif not s.key then
				roles(refs, query, s, span)
			end
		end
		local candidates = require("gf.candidates")
		candidates.nodes(query, { yaml = "(integer_scalar) @id" }, function(node)
			local span = candidates.span(node, query.buf, false)
			if not ranges.intersects(query, span) then
				return
			end
			local s = yaml.selection_at(node, query.buf, vim.treesitter.get_node_text(node, query.buf))
			local url = s and resource(s)
			if url then
				refs[#refs + 1] = { kind = "link", range = span, url = url }
			end
		end)
		return refs
	end,
	---@param _ gf.Context
	---@param ref gf.AyamlWebReference
	---@return gf.Result
	resolve = function(_, ref)
		return { url = ref.url }
	end,
}
