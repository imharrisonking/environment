-- Run in an isolated HOME with lazy.nvim checked out at $PLUGIN_TEST_ROOT/lazy.nvim:
-- nvim --headless -u NONE -i NONE -l tests/neovim-plugins.lua
local ok, err = xpcall(function()
  local root = assert(vim.env.PLUGIN_TEST_ROOT, 'Set PLUGIN_TEST_ROOT to an isolated plugin directory')
  local repo = vim.fn.getcwd()
  vim.opt.rtp:prepend(root .. '/lazy.nvim')
  vim.go.loadplugins = true -- -u NONE disables plugins; Lazy otherwise skips setup.
  local plugins = repo .. '/home/.config/nvim/lua/custom/plugins/'
  local ts = dofile(plugins .. 'treesitter.lua')
  local objects = dofile(plugins .. 'textobjects.lua')
  local image = dofile(plugins .. 'pyworks.lua')[2]
  assert(image.build == false and image.rocks == nil, 'image.nvim must not build Lua rocks')
  local image_options
  local configure_image = image.config
  image.config = function(...)
    local api = require('image')
    local setup = api.setup
    api.setup = function(opts)
      image_options = opts
      return setup(opts)
    end
    configure_image(...)
    api.setup = setup
  end
  require('lazy').setup({ { 'folke/lazy.nvim', branch = 'stable' }, ts, objects, image }, {
    root = root,
    lockfile = root .. '/lazy-lock.json',
    rocks = { enabled = false },
    change_detection = { enabled = false },
    headless = { process = false },
  })

  assert(vim.wait(300000, function()
    local installed = require('nvim-treesitter.config').get_installed()
    for _, lang in ipairs(ts.opts.ensure_installed) do
      if not vim.list_contains(installed, lang) then return false end
    end
    return true
  end, 100), 'Configured parsers did not finish installing')

  -- Exercise the real FileType handler and parser, not just Lua syntax.
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {
    'local function first()', '  return "hello"', 'end',
    '', 'local function second()', '  return 42', 'end',
  })
  vim.bo.filetype = ''
  vim.bo.filetype = 'lua'
  assert(vim.wait(1000, function()
    return vim.bo.indentexpr:find('nvim-treesitter', 1, true) ~= nil
  end), 'Indentation not enabled')
  assert(vim.treesitter.get_parser(0, 'lua'):parse()[1])
  assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], 'Highlighting did not attach')
  assert(vim.bo.indentexpr:find('nvim-treesitter', 1, true), 'Indentation not enabled')
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  local movement = vim.fn.maparg('[f', 'n', false, true)
  assert(type(movement.callback) == 'function', 'Movement mapping missing')
  movement.callback()
  assert(vim.api.nvim_win_get_cursor(0)[1] == 5, 'Movement did not jump to the next function')
  for _, key in ipairs({ 'af', 'if', 'ac', 'ic', 'as' }) do
    assert(type(vim.fn.maparg(key, 'x', false, true).callback) == 'function', key .. ' mapping missing')
  end
  require('lazy').load({ plugins = { 'image.nvim' } })
  assert(image_options and image_options.processor == 'magick_cli')
  assert(vim.fn.isdirectory(vim.fn.stdpath('data') .. '/lazy-rocks/hererocks') == 0,
    'Unexpected hererocks build')
  print('PASS: parsers, highlighting, indentation, textobject movement, and rock-free image setup')
end, debug.traceback)
if not ok then
  vim.api.nvim_err_writeln(err)
  vim.cmd('cquit 1')
end
vim.cmd('qa!')
