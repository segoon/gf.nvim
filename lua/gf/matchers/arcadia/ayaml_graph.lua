local a = require("gf.formats.ayaml")
local t = require("gf.formats.json_yaml")

---Visit a scalar or mapping once, or each item of a sequence.
---@param node TSNode?
---@param visit fun(item:TSNode)
local function items(node, visit)
	node = t.unwrap(node)
	if not node then
		return
	end
	if not t.sequences[node:type()] then
		visit(node)
		return
	end
	for item in node:iter_children() do
		if item:named() and item:type() ~= "comment" then
			visit(item)
		end
	end
end

---@param release TSNode
---@param flow string
---@param buf integer
---@return boolean
local function uses(release, flow, buf)
	for _, field in ipairs({ "flow", "hotfix-flows", "rollback-flows" }) do
		local found = false
		items(t.lookup(release, field, buf), function(choice)
			found = found or t.scalar(choice, buf) == flow or t.scalar(t.lookup(choice, "flow", buf), buf) == flow
		end)
		if found then
			return true
		end
	end
	return false
end

---@param releases TSNode?
---@param flow string
---@param name string
---@param buf integer
---@return TSNode?
local function stage(releases, flow, name, buf)
	local matches = {}
	t.entries(releases, buf, function(_, release)
		if uses(release, flow, buf) then
			local stages = t.lookup(release, "stages", buf)
			local key = t.key(stages, name, buf)
			if key then
				table.insert(matches, key)
			else
				items(stages, function(item)
					local id = t.lookup(item, "id", buf)
					if t.scalar(id, buf) == name then
						table.insert(matches, t.unwrap(id))
					end
				end)
			end
		end
	end)
	return #matches == 1 and matches[1] or nil
end

---@param p (string|integer)[]
---@return boolean
local function flow_choice(p)
	if a.is(p, "ci/actions/*/flow") or a.is(p, "ci/releases/*/flow") then
		return true
	end
	if p[4] == "hotfix-flows" or p[4] == "rollback-flows" then
		return a.is(p, "ci/releases/*/*")
			or a.is(p, "ci/releases/*/*/#")
			or a.is(p, "ci/releases/*/*/flow")
			or a.is(p, "ci/releases/*/*/#/flow")
	end
	return false
end

return {
	desc = "Follow Arcadia CI flow, job and release stage declarations",
	filetypes = { "yaml" },
	discover = require("gf.formats.json_yaml").discover(function(s)
		if s.key then
			return
		end
		local p = s.path
		if
			flow_choice(p)
			or a.is(p, "ci/flows/*/jobs/*/needs")
			or a.is(p, "ci/flows/*/jobs/*/needs/#")
			or a.is(p, "ci/flows/*/jobs/*/stage")
			or a.is(p, "ci/diff-actions/*/source-job/action-id")
			or a.is(p, "ci/diff-actions/*/source-job/job-id")
		then
			return "tag"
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
		local p, buf, name = s.path, ctx.bufnr, s.value
		local flows = a.get(s.root, buf, "ci", "flows")
		local node
		if flow_choice(p) then
			node = t.key(flows, name, buf)
		elseif a.is(p, "ci/flows/*/jobs/*/needs") or a.is(p, "ci/flows/*/jobs/*/needs/#") then
			node = t.key(a.get(flows, buf, p[3], "jobs"), name, buf)
		elseif a.is(p, "ci/flows/*/jobs/*/stage") then
			node = stage(a.get(s.root, buf, "ci", "releases"), p[3], name, buf)
		elseif a.is(p, "ci/diff-actions/*/source-job/*") then
			local actions = a.get(s.root, buf, "ci", "actions")
			if p[5] == "action-id" then
				node = t.key(actions, name, buf)
			elseif p[5] == "job-id" then
				local id = t.scalar(a.get(s.root, buf, "ci", "diff-actions", p[3], "source-job", "action-id"), buf)
				local flow = id and t.scalar(a.get(actions, buf, id, "flow"), buf)
				node = flow and t.key(a.get(flows, buf, flow, "jobs"), name, buf)
			end
		end
		if not node then
			return {}
		end
		local position = t.position(node, name)
		position.path = ctx.filename
		return position
	end,
}
