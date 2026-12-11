local M = {}

---@alias gf.MissingParsers "ignore"|"hint"|"lazy_install"|"install"
---@type gf.MissingParsers
local policy = "ignore"
local background = false
local managed = { "cmake", "json", "make", "yaml" }
local hinted, failed = {}, {}

---Allow a new navigation or setup operation to retry a previous failure.
function M.begin()
	failed = {}
end

---@param lang string
local function install(lang)
	local ok, ts = pcall(require, "nvim-treesitter")
	if ok and type(ts) == "table" and type(ts.install) == "function" then
		if ts.install({ lang }):wait(300000) == false then
			error("nvim-treesitter installer reported failure", 0)
		end
	elseif vim.fn.exists(":TSInstallSync") == 2 then
		vim.cmd.TSInstallSync(lang)
	else
		error("configure nvim-treesitter to provide install() or :TSInstallSync", 0)
	end
end

---@param lang string
---@param during_setup? boolean
---@return boolean
function M.ensure(lang, during_setup)
	local ok, available = pcall(vim.treesitter.language.add, lang)
	if ok and available then
		return true
	end
	if policy == "hint" and not hinted[lang] then
		hinted[lang] = true
		vim.notify(("gf: install the %s Tree-sitter parser to enable navigation"):format(lang), vim.log.levels.INFO)
	elseif (during_setup or policy == "lazy_install") and vim.tbl_contains(managed, lang) and not failed[lang] then
		failed[lang] = true
		local installed, reason = pcall(install, lang)
		if installed then
			ok, available, reason = pcall(vim.treesitter.language.add, lang)
			if ok and available then
				failed[lang] = nil
				return true
			end
			reason = (ok and reason or available) or "parser is still unavailable"
		end
		vim.notify(("gf: could not install %s parser: %s"):format(lang, reason), vim.log.levels.WARN)
	end
	return false
end

---@param value gf.MissingParsers?
function M.validate(value)
	if value ~= nil and not vim.tbl_contains({ "ignore", "hint", "lazy_install", "install" }, value) then
		require("gf.validate").fail("setup", "missing_parsers", value, "Use ignore, hint, lazy_install or install.")
	end
end

---@param value gf.MissingParsers? Validated policy.
function M.setup(value)
	policy = value or "ignore"
	M.begin()
	if policy == "install" then
		for _, lang in ipairs(managed) do
			M.ensure(lang, true)
		end
	end
end

---@param buf integer
---@param lang string
---@return vim.treesitter.LanguageTree?
function M.get(buf, lang)
	if not background and policy ~= "ignore" and not M.ensure(lang) then
		return nil
	end
	return vim.treesitter.get_parser(buf, lang, { error = false })
end

---Viewport updates only consult installed parsers.
---@param callback gf.Discover
---@param range gf.Range
---@return gf.Reference[]
function M.preview(callback, range)
	local previous = background
	background = true
	local ok, refs = pcall(callback, range)
	background = previous
	if not ok then
		error(refs, 0)
	end
	return refs
end

return M
