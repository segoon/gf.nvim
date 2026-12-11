local a = require("gf.formats.ayaml")
local t = require("gf.formats.json_yaml")

return {
	desc = "Follow Arcadia CI tasks to registry files and declared versions",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		if s.key then
			return
		end
		local p = vim.list_slice(s.path)
		local field = table.remove(p)
		if
			a.is(p, "ci/flows/*/jobs/*")
			or a.is(p, "ci/definitions/jobs/*")
			or a.is(p, "jobs/*")
			or a.is(p, "ci/diff-actions/*/compare-job")
			or a.is(p, "ci/diff-actions/*/notify-job")
		then
			if field == "version" then
				return "tag"
			end
			if field == "task" and s.value ~= "dummy" then
				return "file"
			end
		end
	end, function(filename)
		return vim.fs.basename(filename) == "a.yaml" or filename:match("%.a%.yaml$") ~= nil
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		local s = a.selection(ctx)
		if not s then
			return {}
		end
		local p = vim.list_slice(s.path)
		local field = table.remove(p)
		if field ~= "task" and field ~= "version" then
			return {}
		end
		local template = vim.fs.basename(ctx.filename) ~= "a.yaml"
		if
			not (
				a.is(p, "ci/flows/*/jobs/*")
				or a.is(p, "ci/definitions/jobs/*")
				or (template and a.is(p, "jobs/*"))
				or a.is(p, "ci/diff-actions/*/compare-job")
				or a.is(p, "ci/diff-actions/*/notify-job")
			)
		then
			return {}
		end
		local job = a.get(s.root, ctx.bufnr, unpack(p))
		local task = t.scalar(t.lookup(job, "task", ctx.bufnr), ctx.bufnr)
		if not task or task == "dummy" or not task:match("^[%w_./-]+$") then
			return {}
		end
		local path = a.repo_path(ctx, "ci/registry/" .. task .. ".yaml")
		if field == "task" then
			return path and { path = path } or {}
		end
		return a.symbol(path, function(root, buf)
			return t.key(t.lookup(root, "versions", buf), s.value, buf)
		end)
	end,
}
