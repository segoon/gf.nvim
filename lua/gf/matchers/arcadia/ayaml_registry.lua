local a = require("gf.formats.ayaml")
local t = require("gf.formats.json_yaml")

---@param s gf.ScalarSelection
---@param filename string
---@return gf.Kind?
local function classify(s, filename)
	if s.key or s.value == "" or s.value:find("${", 1, true) then
		return
	end
	local p = vim.list_slice(s.path)
	local field = table.remove(p)
	local template = vim.fs.basename(filename) ~= "a.yaml"
	local job = a.is(p, "ci/flows/*/jobs/*")
		or a.is(p, "ci/definitions/jobs/*")
		or (template and a.is(p, "jobs/*"))
		or a.is(p, "ci/diff-actions/*/compare-job")
		or a.is(p, "ci/diff-actions/*/notify-job")
	if field == "version" and job then
		return "tag"
	end
	if
		field == "task"
		and s.value ~= "dummy"
		and s.value:match("^[%w_./-]+$")
		and require("gf.formats.arcadia").relative(s.value)
		and (job or (not template and not a.is(p, "ci/includes")))
	then
		return "file"
	end
end

return {
	desc = "Follow Arcadia CI tasks to registry files and declared versions",
	filetypes = { "yaml" },
	discover = t.discover(classify, function(filename)
		return vim.fs.basename(filename) == "a.yaml" or filename:match("%.a%.yaml$") ~= nil
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		local s = a.selection(ctx)
		if not s or not classify(s, ctx.filename) then
			return {}
		end
		local p = vim.list_slice(s.path)
		local field = table.remove(p)
		local task = s.value
		if field == "version" then
			local job = a.get(s.root, ctx.bufnr, unpack(p))
			task = t.scalar(t.lookup(job, "task", ctx.bufnr), ctx.bufnr)
		end
		if
			not task
			or task == "dummy"
			or not task:match("^[%w_./-]+$")
			or not require("gf.formats.arcadia").relative(task)
		then
			return {}
		end
		local path = a.repo_path(ctx, "ci/registry/" .. task .. (vim.endswith(task, ".yaml") and "" or ".yaml"))
		if field == "task" then
			return path and { path = path } or {}
		end
		return a.symbol(path, function(root, buf)
			return t.key(t.lookup(root, "versions", buf), s.value, buf)
		end)
	end,
}
