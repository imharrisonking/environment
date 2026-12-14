return {
  'nvim-treesitter/nvim-treesitter-textobjects',
  branch = 'main',
  dependencies = { 'nvim-treesitter/nvim-treesitter' },
  config = function()
    require('nvim-treesitter-textobjects').setup({
      move = { set_jumps = true },
      select = {
        lookahead = true,
        selection_modes = {
          ['@parameter.outer'] = 'v',
          ['@function.outer'] = 'V',
          ['@class.outer'] = '<c-v>',
        },
        include_surrounding_whitespace = true,
      },
    })

    local selections = {
      af = { '@function.outer', 'textobjects' },
      ['if'] = { '@function.inner', 'textobjects' },
      ic = { '@class.inner', 'textobjects' },
      ac = { '@class.outer', 'textobjects' },
      ['as'] = { '@local.scope', 'locals' },
    }
    for lhs, capture in pairs(selections) do
      local query, group = capture[1], capture[2]
      vim.keymap.set({ 'x', 'o' }, lhs, function()
        require('nvim-treesitter-textobjects.select').select_textobject(query, group)
      end, { desc = 'Select ' .. query })
    end

    -- Preserve the existing movement keys, including their direction choices.
    local movements = {
      ['[f'] = { 'goto_next_start', '@function.outer' },
      [']['] = { 'goto_next_start', '@class.outer' },
      [']f'] = { 'goto_previous_start', '@function.outer' },
      ['[['] = { 'goto_previous_start', '@class.outer' },
      ['[F'] = { 'goto_previous_end', '@function.outer' },
      ['[]'] = { 'goto_previous_end', '@class.outer' },
    }
    for lhs, movement in pairs(movements) do
      local method, query = movement[1], movement[2]
      vim.keymap.set({ 'n', 'x', 'o' }, lhs, function()
        require('nvim-treesitter-textobjects.move')[method](query, 'textobjects')
      end, { desc = method .. ' ' .. query })
    end
  end,
}
