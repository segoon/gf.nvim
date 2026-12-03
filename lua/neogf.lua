local M = {}

function M.setup(opts)
  local matchers = (opts or {}).matchers or {}

  vim.keymap.set("n", "gf", function()
    local count = vim.v.count
    for _, matcher in ipairs(matchers) do
      if matcher() then
        return
      end
    end

    local prefix = count > 0 and tostring(count) or ""
    vim.cmd("normal! " .. prefix .. "gf")
  end, { desc = "Open file under cursor" })
end

return M
