local t = require("gf.formats.json_yaml")

---@param root TSNode
---@param ns string
---@param buf integer
---@param filename string
---@return string?
local function include(root, ns, buf, filename)
	local node = t.lookup(t.lookup(root, "includes", buf), ns, buf)
	local path = t.scalar(node, buf) or t.scalar(t.lookup(node, "taskfile", buf), buf)
	if not path or path == "" or path:sub(1, 2) == "//" or path:sub(-1) == "/" or path:find("[{}$*?]") then
		return
	end
	path = require("gf.local_path")(path, vim.fs.dirname(filename))
	if not path then
		return
	end
	path = vim.fs.normalize(path, { expand_env = false })
	if vim.fn.isdirectory(path) == 0 then
		return path
	end
end

return {
	desc = "Follow Taskfile tasks and local includes",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s, filename, buf)
		local p = s.path
		if s.key or (p[1] ~= "includes" and p[1] ~= "tasks") then
			return
		end
		local name = vim.fs.basename(filename):lower()
		if
			not name:match("^taskfile%.ya?ml$")
			and not name:match("^taskfile%.dist%.ya?ml$")
			and not (t.lookup(s.root, "version", buf) and t.lookup(s.root, "tasks", buf))
		then
			return
		end
		if p[1] == "includes" and (#p == 2 or (#p == 3 and p[3] == "taskfile")) then
			return "file"
		end
		if
			p[1] == "tasks"
			and ((p[3] == "deps" and #p == 4) or ((p[3] == "cmds" or p[3] == "deps") and #p == 5 and p[5] == "task"))
		then
			return "tag"
		end
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		if not ctx.filename then
			return {}
		end
		local s = t.selection(ctx)
		if not s or s.key then
			return {}
		end
		local root, buf, path = s.root, ctx.bufnr, ctx.filename
		local tasks = t.unwrap(t.lookup(root, "tasks", buf))
		local name = vim.fs.basename(path):lower()
		if
			not name:match("^taskfile%.ya?ml$")
			and not name:match("^taskfile%.dist%.ya?ml$")
			and not (t.lookup(root, "version", buf) and tasks and t.maps[tasks:type()])
		then
			return {}
		end
		local p = s.path
		if p[1] == "includes" and type(p[2]) == "string" and (#p == 2 or (#p == 3 and p[3] == "taskfile")) then
			local dest = include(root, p[2], buf, path)
			return dest and { path = dest } or {}
		end
		if
			p[1] ~= "tasks"
			or type(p[2]) ~= "string"
			or type(p[4]) ~= "number"
			or not ((p[3] == "deps" and #p == 4) or ((p[3] == "deps" or p[3] == "cmds") and #p == 5 and p[5] == "task"))
		then
			return {}
		end
		local task = s.value
		if task:find("[{}$*?]") then
			return {}
		end
		local seen = { [vim.uv.fs_realpath(path) or path] = true }
		while task:find(":", 1, true) do
			local ns, rest = task:match("^([^:]+):(.+)$")
			local dest = ns and include(root, ns, buf, path)
			if not dest then
				return {}
			end
			local real = vim.uv.fs_realpath(dest) or dest
			if seen[real] then
				return {}
			end
			seen[real] = true
			buf = require("gf.navigation").find_buffer(dest)
			if not buf or not vim.api.nvim_buf_is_loaded(buf) then
				if vim.fn.filereadable(dest) == 0 then
					return { path = dest }
				end
				buf = buf or vim.fn.bufadd(dest)
				vim.fn.bufload(buf)
			end
			path, task, root = dest, rest, t.root(buf, "yaml")
			if not root then
				return {}
			end
		end
		return {
			path = path,
			locate = function(target)
				return t.position(t.key(t.lookup(root, "tasks", target), task, target), task)
			end,
		}
	end,
}
