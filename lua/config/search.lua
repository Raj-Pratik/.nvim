local M = {}

-- Session-wide search options; both start disabled
M.options = {
  case_sensitive = false,
  whole_word = false,
}

local labels = {
  case_sensitive = "Match case",
  whole_word = "Whole word",
}

function M.toggle(option)
  M.options[option] = not M.options[option]
  vim.notify(
    string.format("%s %s", labels[option], M.options[option] and "enabled" or "disabled"),
    vim.log.levels.INFO,
    { title = "Search" }
  )
  pcall(function()
    require("lualine").refresh()
  end)
end

-- ripgrep flags for the current options
function M.rg_args()
  local args = { M.options.case_sensitive and "--case-sensitive" or "--ignore-case" }
  if M.options.whole_word then
    table.insert(args, "--word-regexp")
  end
  return args
end

function M.statusline()
  return string.format(
    "Aa:%s  W:%s",
    M.options.case_sensitive and "on" or "off",
    M.options.whole_word and "on" or "off"
  )
end

return M
