local M = {}

---@alias gf.MissingParsers "ignore"|"hint"|"lazy_install"|"install"
---@type gf.MissingParsers
local policy = "ignore"
local managed = { "cmake", "json", "make", "yaml" }
local hinted, failed = {}, {}

---Allow a new navigation or setup operation to retry a previous failure.
function M.begin()
	failed = {}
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
		local reason
		if vim.fn.exists(":TSInstallSync") ~= 2 then
			reason = "configure nvim-treesitter (master) to provide :TSInstallSync"
		else
			local installed, err = pcall(vim.cmd.TSInstallSync, lang)
			if installed then
				ok, available, reason = pcall(vim.treesitter.language.add, lang)
				if ok and available then
					failed[lang] = nil
					return true
				end
				reason = (ok and reason or available) or "parser is still unavailable"
			else
				reason = err
			end
		end
		vim.notify(("gf: could not install %s parser: %s"):format(lang, reason), vim.log.levels.WARN)
	end
	return false
end

---@param value gf.MissingParsers?
function M.setup(value)
	if value ~= nil and not vim.tbl_contains({ "ignore", "hint", "lazy_install", "install" }, value) then
		require("gf.validate").fail("setup", "missing_parsers", value, "Use ignore, hint, lazy_install or install.")
	end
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
	if policy ~= "ignore" and not M.ensure(lang) then
		return nil
	end
	return vim.treesitter.get_parser(buf, lang, { error = false })
end

return M
