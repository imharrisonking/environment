local koda = require('koda')

local function build(variant)
  local c = koda.get_palette(variant)
  local bar_bg = koda.blend(c.line, c.bg, 0.45)
  local mid_bg = c.line

  local b = { fg = c.fg, bg = mid_bg }
  local c_sec = { fg = c.fg, bg = bar_bg }

  return {
    normal = {
      a = { fg = c.bg, bg = c.keyword, gui = 'bold' },
      b = b,
      c = c_sec,
    },
    insert = {
      a = { fg = c.bg, bg = c.fg, gui = 'bold' },
      b = b,
      c = c_sec,
    },
    visual = {
      a = { fg = c.bg, bg = c.warning, gui = 'bold' },
      b = b,
      c = c_sec,
    },
    replace = {
      a = { fg = c.bg, bg = c.danger, gui = 'bold' },
      b = b,
      c = c_sec,
    },
    command = {
      a = { fg = c.bg, bg = c.info, gui = 'bold' },
      b = b,
      c = c_sec,
    },
    terminal = {
      a = { fg = c.bg, bg = c.cyan, gui = 'bold' },
      b = b,
      c = c_sec,
    },
    inactive = {
      a = { fg = c.comment, bg = bar_bg },
      b = { fg = c.comment, bg = bar_bg },
      c = { fg = c.comment, bg = bar_bg },
    },
  }
end

-- Determine variant from active colors_name (e.g. "koda-light" -> "light", "koda" -> nil/auto)
local name = vim.g.colors_name or ''
local variant = name:match('^koda%-(.+)$')
return build(variant)
