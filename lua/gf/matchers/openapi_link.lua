local methods =
	{ get = true, put = true, post = true, delete = true, options = true, head = true, patch = true, trace = true }
return {
	desc = "Follow OpenAPI links to local operation IDs",
	filetypes = { "json", "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		local p = s.path
		if
			not s.key
			and p[#p] == "operationId"
			and (p[1] == "components" and p[2] == "links" or p[1] == "paths" and p[6] == "links")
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
		local t = require("gf.formats.json_yaml")
		local s = t.selection(ctx)
		if not s or s.key then
			return {}
		end
		local p = s.path
		if p[#p] ~= "operationId" then
			return {}
		end
		local reusable = #p == 4 and p[1] == "components" and p[2] == "links"
		local inline = #p == 8
			and p[1] == "paths"
			and type(p[2]) == "string"
			and p[2]:sub(1, 1) == "/"
			and methods[p[3]]
			and p[4] == "responses"
			and p[6] == "links"
		if not (inline or reusable) then
			return {}
		end
		local version = t.scalar(t.lookup(s.root, "openapi", ctx.bufnr), ctx.bufnr)
		if not version or not version:match("^3%.") then
			return {}
		end
		return {
			path = ctx.filename,
			locate = function(buf)
				local hits = {}
				t.entries(t.lookup(s.root, "paths", buf), buf, function(path, item)
					if path:sub(1, 1) ~= "/" then
						return
					end
					t.entries(item, buf, function(method, op)
						local id = methods[method] and t.lookup(op, "operationId", buf)
						if id and t.scalar(id, buf) == s.value then
							table.insert(hits, t.unwrap(id))
						end
					end)
				end)
				if #hits > 1 then
					return { error = "gf: ambiguous operationId " .. s.value }
				end
				return t.position(hits[1], s.value)
			end,
		}
	end,
}
