local a = require("gf.formats.ayaml")
local arcadia = require("gf.formats.arcadia")
local t = require("gf.formats.json_yaml")

---@param s gf.ScalarSelection
---@param filename string
---@param buf integer
---@return gf.Kind?
local function classify(s, filename, buf)
	if s.key or not filename:find("/ci/registry/", 1, true) then
		return
	end
	local root = arcadia.root(buf, filename)
	local entry = root and vim.fs.relpath(vim.fs.joinpath(root, "ci/registry"), filename)
	if not entry then
		return
	end
	local field = s.path[#s.path]
	local yaml = vim.endswith(entry, ".yaml")
	if field == "sources" and (yaml or (vim.startswith(entry, "projects/") and #s.path == 1)) then
		local relative = s.value:gsub("^/", "")
		if s.value == "/" or arcadia.relative(relative) then
			return "file"
		end
	elseif yaml and field == "maintainers" and s.value:match("^[%w][%w_%-]*$") then
		return "link"
	elseif
		yaml
		and field == "name"
		and s.path[#s.path - 1] == "sandbox-task"
		and s.value ~= ""
		and not s.value:find("[$%c]")
	then
		return "link"
	end
end

return {
	desc = "Follow Arcadia CI registry sources, maintainers and Sandbox tasks",
	filetypes = { "yaml" },
	discover = t.discover(classify, function(filename)
		return filename:find("/ci/registry/", 1, true) ~= nil
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		local s = t.selection(ctx)
		local kind = s and ctx.filename and classify(s, ctx.filename, ctx.bufnr)
		if kind == "file" then
			local relative = s.value == "/" and "." or s.value:gsub("^/", "")
			return { path = a.repo_path(ctx, relative) }
		elseif kind == "link" then
			if s.path[#s.path] == "maintainers" then
				return { url = arcadia.abc(s.value) }
			end
			return { url = "https://sandbox.yandex-team.ru/tasks?type=" .. arcadia.component(s.value) }
		end
		return {}
	end,
}
