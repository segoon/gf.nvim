local arcadia = require("gf.formats.arcadia")
local is = require("gf.formats.ayaml").is
local M = {}

---@param s gf.ScalarSelection
---@param buf integer
---@return string?
---@return string?
function M.field(s, buf)
	if s.key then
		return
	end
	local p, v = s.path, s.value
	if is(p, "extends") or is(p, "extends/#") then
		return "preset", v
	end
	if is(p, "rules/#") then
		return "rules", v
	end
	if is(p, "skills/#") then
		local skill = v:match("^skillstore://([%w_%-]+)$")
		if skill then
			return "url", "https://skillstore.yandex-team.ru/skills/" .. skill
		end
		return "skills", v
	end
	if is(p, "hooks/aisuite/#/path") then
		local yaml = require("gf.formats.json_yaml")
		local name = require("gf.formats.ayaml").get(s.root, buf, "hooks", "aisuite", tostring(p[3] - 1), "name")
		if yaml.scalar(name, buf) then
			return "root", v
		end
	end
end

---@param v string
---@return string?
local function local_file(v)
	local path = v:match("^file://(.+)$")
	if not path or path:find("[%c%$]") or ("/" .. path .. "/"):find("/%.%./") or ("/" .. path .. "/"):find("/%./") then
		return
	end
	if vim.startswith(path, "~/") then
		return vim.fs.joinpath(vim.uv.os_homedir(), path:sub(3))
	end
	if vim.fn.isabsolutepath(path) == 1 then
		return path
	end
end

---@param v string
---@return boolean
function M.valid(v)
	return arcadia.relative(v) or local_file(v) ~= nil
end

---@param path string
---@return string?
local function kind(path)
	local st = vim.uv.fs_stat(path)
	return st and st.type
end

---@param path string
---@return boolean
local function globbed(path)
	return path:find("[*?%[]") ~= nil
end

---Walk only the fixed parent and stop at the second qualifying match.
---@param pattern string
---@param skill boolean
---@return string? path
---@return boolean? ambiguous
local function unique(pattern, skill)
	local prefix = pattern:sub(1, assert(pattern:find("[*?%[]")) - 1)
	local dir = prefix:match("^(.*)/") or ""
	if dir == "" then
		dir = "/"
	end
	local relative = pattern:sub(#dir + 1):gsub("^/", "")
	local depth = relative:find("**", 1, true) and math.huge or select(2, relative:gsub("/", "")) + 1
	if kind(dir) ~= "directory" then
		return
	end
	local ok, matcher = pcall(vim.glob.to_lpeg, relative)
	if not ok then
		return
	end
	local found
	for name in vim.fs.dir(dir, { depth = depth }) do
		if matcher:match(name) then
			local path = vim.fs.joinpath(dir, name)
			if skill then
				path = vim.fs.joinpath(path, "SKILL.md")
			end
			if kind(path) == "file" then
				if found then
					return nil, true
				end
				found = path
			end
		end
	end
	return found
end

---@param base string
---@param value string
---@param root string?
---@return string?
function M.resolve(base, value, root)
	local path = local_file(value)
	if not path then
		if not root or not arcadia.relative(value) then
			return
		end
		local direct = vim.fs.joinpath(root, value)
		if base == "preset" then
			if globbed(value) then
				return
			end
			local preset = vim.fs.joinpath(root, "ai/artifacts/presets", value .. ".yaml")
			if vim.endswith(value, ".aisuite.yaml") and not kind(preset) then
				return direct
			end
			return preset
		end
		local registry = vim.fs.joinpath(root, "ai/artifacts", base, value)
		if globbed(value) then
			local match, ambiguous = unique(registry, base == "skills")
			if match or ambiguous then
				return match
			end
			return unique(direct, base == "skills")
		end
		if kind(registry) then
			path = registry
		elseif kind(direct) then
			path = direct
		else
			return
		end
	end
	if globbed(path) then
		return unique(path, base == "skills")
	end
	if base == "skills" then
		local entry = vim.fs.joinpath(path, "SKILL.md")
		if kind(entry) or not kind(path) then
			return entry
		end
		return unique(vim.fs.joinpath(path, "**", "*"), true)
	end
	return path
end
return M
