local M = {}

-- Pairs to auto-close
local pairs = {
  ["("] = ")",
  ["["] = "]",
  ["{"] = "}",
  ["<"] = ">",
  ['"'] = '"',
  ["'"] = "'",
}

function M.setup()
  vim.keymap.set("i", "(", function() return M.wrap_pair("(") end, { expr = true })
  vim.keymap.set("i", "[", function() return M.wrap_pair("[") end, { expr = true })
  vim.keymap.set("i", "{", function() return M.wrap_pair("{") end, { expr = true })
  vim.keymap.set("i", "<", function() return M.wrap_pair("<") end, { expr = true })
  vim.keymap.set("i", "'", function() return M.wrap_pair("'") end, { expr = true })
  vim.keymap.set("i", '"', function() return M.wrap_pair('"') end, { expr = true })
end

function M.wrap_pair(open)
  local close = pairs[open]
  local col = vim.fn.col(".")
  local line = vim.api.nvim_get_current_line()
  local after = line:sub(col, col)

  -- If already a closing character after the cursor, just move right
  if after == close then
    return open
  end

  return open .. close .. "<Left>"
end

return M
