return {
  'nvim-lualine/lualine.nvim',
  enabled = true,
  lazy = false,
  event = { 'BufReadPost', 'BufNewFile', 'VeryLazy' },
  config = function()
    local function diff_source()
      local gitsigns = vim.b.gitsigns_status_dict
      if gitsigns then
        return {
          added = gitsigns.added,
          modified = gitsigns.changed,
          removed = gitsigns.removed,
        }
      end
    end

    require('lualine').setup {
      options = {
        theme = 'auto',
        globalstatus = true,
        icons_enabled = true,
        component_separators = '',
        section_separators = '',
      },
      sections = {
        lualine_a = { 'mode' },
        lualine_b = {
          { 'branch', icons_enabled = false },
          {
            'diff',
            source = diff_source,
            symbols = { added = '+', modified = '~', removed = '-' },
            diff_color = {
              added = { gui = 'bold' },
              modified = { gui = 'bold' },
              removed = { gui = 'bold' },
            },
          },
        },
        lualine_c = {},
        lualine_x = {
          {
            'diagnostics',
            sources = { 'nvim_diagnostic' },
            sections = { 'error', 'warn' },
            symbols = {
              error = require('config.icons').diagnostics.Error,
              warn = require('config.icons').diagnostics.Warning,
            },
          },
          'encoding',
          function()
            local filetype = vim.bo.filetype
            if filetype == '' then
              return ''
            end

            local filetype_map = {
              python = 'Python',
              lua = 'Lua',
              javascript = 'JavaScript',
              javascriptreact = 'JavaScript JSX',
              typescript = 'TypeScript',
              typescriptreact = 'TypeScript TSX',
              go = 'Go',
              rust = 'Rust',
              cpp = 'C++',
              c = 'C',
              html = 'HTML',
              css = 'CSS',
              scss = 'SCSS',
              json = 'JSON',
              yaml = 'YAML',
              xml = 'XML',
              markdown = 'Markdown',
              sh = 'Shell',
              bash = 'Bash',
              zsh = 'Zsh',
              vim = 'Vim',
              java = 'Java',
              php = 'PHP',
              ruby = 'Ruby',
              swift = 'Swift',
              kotlin = 'Kotlin',
              dart = 'Dart',
              sql = 'SQL',
            }

            local display_name = filetype_map[filetype] or filetype:gsub('^%l', string.upper)

            if filetype == 'python' then
              local venv = vim.fn.environ()['VIRTUAL_ENV'] or vim.fn.environ()['CONDA_DEFAULT_ENV']
              if venv then
                local env_name = vim.fn.fnamemodify(venv, ':t')

                -- Check for pyvenv.cfg to get the actual project name
                local pyvenv_cfg = venv .. '/pyvenv.cfg'
                if vim.fn.filereadable(pyvenv_cfg) == 1 then
                  local lines = vim.fn.readfile(pyvenv_cfg)
                  for _, line in ipairs(lines) do
                    local project_name = line:match('^prompt = "?([^"]*)"?')
                    if project_name then
                      env_name = project_name
                      break
                    end
                  end
                end

                if not vim.g.python_version_cache then
                  local handle = io.popen 'python --version 2>&1'
                  if handle then
                    local result = handle:read '*a'
                    handle:close()
                    vim.g.python_version_cache = result:match 'Python (%d+%.%d+%.%d+)' or ''
                  end
                end
                local version = vim.g.python_version_cache
                if version and version ~= '' then
                  return string.format('%s (%s) %s', display_name, env_name, version)
                else
                  return string.format('%s (%s)', display_name, env_name)
                end
              else
                return string.format('%s (base)', display_name)
              end
            else
              return display_name
            end
          end,
        },
        lualine_y = {},
        lualine_z = {},
      },
      inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {},
        lualine_x = {},
        lualine_y = {},
        lualine_z = {},
      },
    }

    vim.opt.laststatus = 3
    vim.opt.cmdheight = 1
    vim.opt.showmode = false
  end,
}
