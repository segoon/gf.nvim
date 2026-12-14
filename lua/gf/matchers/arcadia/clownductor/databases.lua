local doc = require("gf.formats.json_yaml")
local is = require("gf.formats.ayaml").is
local M = {}

---@param value unknown
---@return boolean
local function identifier(value)
	return type(value) == "string" and value:match("^[%w][%w_.%-]*$") ~= nil
end

---@param selection gf.ScalarSelection
---@param buf integer
---@param filename string
---@return string? service
---@return string? db_type
function M.context(selection, buf, filename)
	local path, owner, start = selection.path, selection.root, 1
	if path[1] == "service" then
		owner, start = doc.lookup(owner, "service", buf), 2
	elseif path[1] == "aliases" and type(path[2]) == "number" then
		owner, start = doc.lookup(doc.lookup(owner, "aliases", buf), tostring(path[2] - 1), buf), 3
	end
	local tail = vim.list_slice(path, start)
	if not (is(tail, "mdb/#/uplatform_db_name") or is(tail, "mdb/#/clusters/#/cluster_name")) then
		return
	end
	local db = doc.lookup(doc.lookup(owner, "mdb", buf), tostring(tail[2] - 1), buf)
	local kind = doc.scalar(doc.lookup(db, "db_type", buf), buf)
	local service = doc.scalar(doc.lookup(owner, "name", buf), buf)
	local dir = vim.fs.dirname(filename)
	if not service and path[1] ~= "aliases" and vim.fs.basename(dir) == "uplatform" then
		service = vim.fs.basename(vim.fs.dirname(dir))
	end
	if identifier(service) and identifier(kind) and identifier(selection.value) then
		return service, kind
	end
end

local routes = {
	pgaas = "managed-postgresql",
	mongo = "managed-mongodb",
	redis = "managed-redis",
	clickhouse = "managed-clickhouse",
	mysql = "managed-mysql",
}

---@param result vim.SystemCompleted
---@param name string
---@param db_type string
---@return string? url
---@return string? error
local function destination(result, name, db_type)
	if result.code ~= 0 then
		return nil, "UPlatform lookup failed for " .. name .. " (exit " .. result.code .. ")"
	end
	local ok, page = pcall(vim.json.decode, result.stdout or "")
	if not ok or type(page) ~= "table" or type(page.dependencies) ~= "table" then
		return nil, "Invalid UPlatform response for " .. name
	end
	local dep = #page.dependencies == 1 and page.dependencies[1]
	local attrs = type(dep) == "table" and dep.provider_dependency_attributes
	local cluster = type(attrs) == "table" and attrs.mdb_cluster
	if
		type(cluster) ~= "table"
		or cluster.cluster_name ~= name
		or cluster.db_type ~= db_type
		or not identifier(cluster.folder_id)
		or not identifier(cluster.mdb_cluster_id)
		or page.next_page_token and page.next_page_token ~= ""
	then
		return nil, "Could not identify a unique MDB cluster for " .. name
	end
	local path = db_type == "ydb" and "ydb/databases" or routes[db_type] .. "/cluster"
	return ("https://yc.yandex-team.ru/folders/%s/%s/%s/overview"):format(
		cluster.folder_id,
		path,
		cluster.mdb_cluster_id
	)
end

---@param service string
---@param name string
---@param db_type string
---@param cwd string
---@return gf.DeferredUrl?
function M.cluster(service, name, db_type, cwd)
	if not routes[db_type] and db_type ~= "ydb" then
		return nil
	end
	return {
		resolve_url = function(done)
			local args = {
				"ya",
				"tool",
				"uplatform",
				"api",
				"dependencies",
				"search",
				"--microservice-slug",
				service,
				"--dependency-type",
				"mdb_cluster",
				"--attribute-name",
				"cluster_name",
				"--attribute-value",
				name,
				"--page-size",
				"2",
			}
			local ok = pcall(
				vim.system,
				args,
				{ cwd = cwd, text = true, timeout = 15000 },
				vim.schedule_wrap(function(result)
					done(destination(result, name, db_type))
				end)
			)
			if not ok then
				done(nil, "Could not start ya tool uplatform for " .. name)
			end
		end,
	}
end

return M
