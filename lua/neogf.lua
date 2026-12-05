local M = {}
local matchers = {}

function M.gf()
  local count = vim.v.count
  for _, matcher in ipairs(matchers) do
    if matcher() then
      return
    end
  end

  local prefix = count > 0 and tostring(count) or ""
  vim.cmd("normal! " .. prefix .. "gf")
end

function M.setup(opts)
  matchers = (opts or {}).matchers or {}
  vim.keymap.set("n", "gf", M.gf, { desc = "Open file under cursor" })
end

return M
