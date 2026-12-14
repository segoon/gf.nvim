local a = require("gf.formats.ayaml")
local t = require("gf.formats.json_yaml")

local release = "ci/releases/*/pci-dss"
local services = release .. "/services"
local packages = "ci/pci-dss/services/*/packages"

---@param p (string|integer)[]
---@param field string
---@return boolean
local function scalar_or_item(p, field)
	return a.is(p, field) or a.is(p, field .. "/#")
end

return {
	desc = "Follow Arcadia PCI DSS services, configurations and package manifests",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		if s.key then
			return
		end
		local p = s.path
		local entry = type(p[6]) == "number" and services .. "/#" or services
		if scalar_or_item(p, packages) or a.is(p, entry .. "/config") then
			return "file"
		end
		if scalar_or_item(p, entry .. "/ids") or scalar_or_item(p, release) or scalar_or_item(p, services) then
			return "tag"
		end
	end, function(filename)
		return vim.fs.basename(filename) == "a.yaml"
	end),
	---@param ctx gf.Context
	---@return gf.Result
	resolve = function(ctx)
		if not ctx.filename or vim.fs.basename(ctx.filename) ~= "a.yaml" then
			return {}
		end
		local s = a.selection(ctx)
		if not s then
			return {}
		end
		local p, path = s.path, ctx.filename
		local entry = type(p[6]) == "number" and services .. "/#" or services
		if scalar_or_item(p, packages) or a.is(p, entry .. "/config") then
			path = a.repo_path(ctx, s.value)
			return path and { path = path } or {}
		end
		if scalar_or_item(p, entry .. "/ids") then
			local node = a.get(s.root, ctx.bufnr, "ci", "releases", p[3], "pci-dss", "services")
			if type(p[6]) == "number" then
				node = t.lookup(node, tostring(p[6] - 1), ctx.bufnr)
			end
			path = a.repo_path(ctx, t.scalar(t.lookup(node, "config", ctx.bufnr), ctx.bufnr))
		elseif not (scalar_or_item(p, release) or scalar_or_item(p, services)) then
			return {}
		end
		return a.symbol(path, function(root, buf)
			return t.key(a.get(root, buf, "ci", "pci-dss", "services"), s.value, buf)
		end)
	end,
}
