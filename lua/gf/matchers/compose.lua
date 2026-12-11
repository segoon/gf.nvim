return {
	desc = "Follow Compose service dependencies and inheritance",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		local p = s.path
		if p[1] ~= "services" then
			return
		end
		if p[3] == "extends" and not s.key then
			if #p == 3 or p[4] == "service" then
				return "tag"
			end
			if p[4] == "file" then
				return "file"
			end
		elseif p[3] == "depends_on" and #p == 4 and (s.key or type(p[4]) == "number") then
			return "tag"
		end
	end, function(filename)
		return vim.fs.basename(filename):gsub("^docker%-", ""):match("^compose%.") ~= nil
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		if not ctx.filename then
			return {}
		end
		local stem = vim.fs.basename(ctx.filename):match("^(.*)%.ya?ml$")
		if not stem then
			return {}
		end
		stem = stem:gsub("^docker%-", "")
		if stem ~= "compose" and stem ~= "compose.override" then
			return {}
		end
		local t = require("gf.formats.json_yaml")
		local s = t.selection(ctx)
		if not s then
			return {}
		end
		local p, v = s.path, s.value
		if p[1] ~= "services" or type(p[2]) ~= "string" or v:find("%$") then
			return {}
		end
		local dest = ctx.filename
		if p[3] == "extends" and not s.key and #p == 4 and (p[4] == "file" or p[4] == "service") then
			local services = t.lookup(s.root, "services", ctx.bufnr)
			local service = t.lookup(services, p[2], ctx.bufnr)
			local extends = t.lookup(service, "extends", ctx.bufnr)
			local file = t.lookup(extends, "file", ctx.bufnr)
			if file then
				local path = t.scalar(file, ctx.bufnr)
				if not path or path == "" or path:find("%$") then
					return {}
				end
				local base = stem == "compose" and vim.fs.dirname(dest) or nil
				dest = require("gf.local_path")(path, base)
				if not dest then
					return {}
				end
				if p[4] == "file" then
					return { path = dest }
				end
			end
		elseif
			not (
				(p[3] == "extends" and #p == 3 and not s.key)
				or (p[3] == "depends_on" and #p == 4 and (s.key or type(p[4]) == "number"))
			)
		then
			return {}
		end
		return {
			path = dest,
			locate = function(buf)
				local root = buf == ctx.bufnr and s.root or t.root(buf, "yaml")
				if not root then
					return {}
				end
				local key = t.key(t.lookup(root, "services", buf), v, buf)
				if not key and stem == "compose.override" and buf == ctx.bufnr then
					return {}
				end
				return t.position(key, v)
			end,
		}
	end,
}
