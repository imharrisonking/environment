return {
    'folke/snacks.nvim',
    -- Load after colorscheme plugins to avoid startup flash on dashboard redraw.
    priority = 900,
    lazy = false,
    ---@type snacks.Config
    opts = {
        bigfile = { enabled = true },
        dashboard = { enabled = true, sections = {
            { section = 'keys', gap = 1, padding = 1 },
        } },
        explorer = {
            enabled = true,
            git_untracked = true,
            git_status = true,
            git_status_open = true,
            hidden = true,
            ignored = false,
            respect_gitignore = false,
        },
        image = {
            enabled = true,
            force = true,
        },
        indent = { enabled = false },
        input = { enabled = true },
        notifier = {
            enabled = true,
            timeout = 3000,
        },
        picker = {
            enabled = true,
            formatters = {
                file = {
                    icon_width = 3,
                },
            },
            sources = {
                files = {
                    hidden = true,
                    ignored = false,
                    respect_gitignore = false,
                },
                grep = {},
            },
        },
        quickfile = { enabled = true },
        scope = { enabled = true },
        scroll = { enabled = true },
        statuscolumn = { enabled = true },
        words = { enabled = true },
        styles = {
            notification = {
                -- wo = { wrap = true } -- Wrap notifications
            },
        },
    },
    keys = {
        -- Replace Telescope keymaps with Snacks equivalents
        {
            '<leader>ff',
            function()
                Snacks.picker.files {
                    hidden = true,
                    ignored = false,
                    respect_gitignore = false,
                }
            end,
            desc = 'Find Files (Snacks)',
        },
        {
            '<leader>fi',
            function()
                Snacks.picker.grep {
                    ignored = false,
                    respect_gitignore = false,
                }
            end,
            desc = 'Find in Files (Snacks)',
        },
        {
            '<leader>fg', -- Alternative telescope grep
            function()
                Snacks.picker.grep {
                    ignored = false,
                    respect_gitignore = false,
                }
            end,
            desc = 'Find in Files (Snacks)',
        },
        {
            '<leader>fa',
            function()
                Snacks.picker.files { hidden = true }
            end,
            desc = 'Find All Files (Snacks)',
        },

        -- File Explorer - replaces neo-tree
        {
            '<leader>e',
            function()
                local cwd = vim.uv.cwd()
                if not cwd or cwd == '' or vim.fn.isdirectory(cwd) ~= 1 then
                    cwd = vim.fn.getcwd()
                end
                if not cwd or cwd == '' or vim.fn.isdirectory(cwd) ~= 1 then
                    local buf_dir = vim.fn.expand '%:p:h'
                    cwd = (buf_dir ~= '' and vim.fn.isdirectory(buf_dir) == 1) and buf_dir or vim.uv.os_homedir()
                end
                Snacks.picker.explorer {
                    cwd = cwd,
                    hidden = true,
                    ignored = true,
                    no_ignore = true,
                    no_ignore_vcs = true,
                    git_untracked = true,
                    git_status = true,
                    git_status_open = true,
                    layout = { preset = 'default', preview = true },
                    jump = { close = true },
                }
            end,
            desc = 'File Explorer (Float)',
        },
        {
            '<leader><tab>',
            function()
                local cwd = vim.uv.cwd()
                if not cwd or cwd == '' or vim.fn.isdirectory(cwd) ~= 1 then
                    cwd = vim.fn.getcwd()
                end
                if not cwd or cwd == '' or vim.fn.isdirectory(cwd) ~= 1 then
                    local buf_dir = vim.fn.expand '%:p:h'
                    cwd = (buf_dir ~= '' and vim.fn.isdirectory(buf_dir) == 1) and buf_dir or vim.uv.os_homedir()
                end
                Snacks.explorer {
                    cwd = cwd,
                    hidden = true,
                    git_untracked = true,
                    git_status = true,
                    git_status_open = true,
                    ignored = false,
                }
            end,
            desc = 'Explorer (Sidebar)',
        },
        {
            '<leader>p',
            function()
                Snacks.picker.lsp_symbols()
            end,
            desc = 'LSP Document Symbols',
        },

        -- Buffers with enhanced features (alternative to Telescope buffers)
        {
            '<leader>b',
            function()
                Snacks.picker.buffers {
                    win = {
                        input = {
                            keys = {
                                ['dd'] = 'bufdelete',
                                ['<c-d>'] = { 'bufdelete', mode = { 'n', 'i' } },
                            },
                        },
                        list = { keys = { ['dd'] = 'bufdelete' } },
                    },
                }
            end,
            desc = 'Open Buffers',
        },

        -- Git operations (complement existing git.lua)
        {
            '<leader>gb',
            function()
                Snacks.picker.git_branches()
            end,
            desc = 'Git Branches',
        },
        {
            '<leader>gl',
            function()
                Snacks.picker.git_log()
            end,
            desc = 'Git Log',
        },
        {
            '<leader>gL',
            function()
                Snacks.picker.git_log_line()
            end,
            desc = 'Git Log Line',
        },
        {
            '<leader>gS',
            function()
                Snacks.picker.git_stash()
            end,
            desc = 'Git Stash',
        },
        {
            '<leader>gf',
            function()
                Snacks.picker.git_log_file()
            end,
            desc = 'Git Log File',
        },

        -- LSP Navigation
        {
            '<leader>gd',
            function()
                Snacks.picker.lsp_definitions()
            end,
            desc = 'LSP Definitions',
        },
        {
            '<leader>gr',
            function()
                Snacks.picker.lsp_references()
            end,
            desc = 'LSP References',
        },
        {
            '<leader>gi',
            function()
                Snacks.picker.lsp_implementations()
            end,
            desc = 'LSP Implementations',
        },
        {
            '<leader>gt',
            function()
                Snacks.picker.lsp_type_definitions()
            end,
            desc = 'LSP Type Definitions',
        },

        -- Search enhancements (non-conflicting with Telescope)
        {
            '<leader>s"',
            function()
                Snacks.picker.registers()
            end,
            desc = 'Registers',
        },
        {
            '<leader>sa',
            function()
                Snacks.picker.autocmds()
            end,
            desc = 'Autocmds',
        },
        {
            '<leader>sC',
            function()
                Snacks.picker.commands()
            end,
            desc = 'Commands',
        },
        {
            '<leader>sH',
            function()
                Snacks.picker.highlights()
            end,
            desc = 'Highlights',
        },
        {
            '<leader>si',
            function()
                Snacks.picker.icons()
            end,
            desc = 'Icons',
        },
        {
            '<leader>sj',
            function()
                Snacks.picker.jumps()
            end,
            desc = 'Jumps',
        },
        {
            '<leader>sl',
            function()
                Snacks.picker.loclist()
            end,
            desc = 'Location List',
        },
        {
            '<leader>sm',
            function()
                Snacks.picker.marks()
            end,
            desc = 'Marks',
        },
        {
            '<leader>sM',
            function()
                Snacks.picker.man()
            end,
            desc = 'Man Pages',
        },
        {
            '<leader>sp',
            function()
                Snacks.picker.lazy()
            end,
            desc = 'Search for Plugin Spec',
        },
        {
            '<leader>sq',
            function()
                Snacks.picker.qflist()
            end,
            desc = 'Quickfix List',
        },
        {
            '<leader>su',
            function()
                Snacks.picker.undo()
            end,
            desc = 'Undo History',
        },
        {
            '<leader>uC',
            function()
                Snacks.picker.colorschemes()
            end,
            desc = 'Colorschemes',
        },

        -- Utility features
        {
            '<leader>`',
            function()
                Snacks.terminal()
            end,
            desc = 'Toggle Terminal',
        },
        {
            '<leader>Z',
            function()
                Snacks.zen.zoom()
            end,
            desc = 'Toggle Zoom',
        },
        {
            '<leader>.',
            function()
                Snacks.scratch()
            end,
            desc = 'Toggle Scratch Buffer',
        },
        {
            '<leader>S',
            function()
                Snacks.scratch.select()
            end,
            desc = 'Select Scratch Buffer',
        },
        {
            '<leader>n',
            function()
                Snacks.notifier.show_history()
            end,
            desc = 'Notification History',
        },
        {
            'Q',
            function()
                Snacks.bufdelete()
            end,
            desc = 'Delete Buffer',
        },
        {
            '<leader>cR',
            function()
                Snacks.rename.rename_file()
            end,
            desc = 'Rename File',
        },
        {
            '<leader>gB',
            function()
                Snacks.gitbrowse()
            end,
            desc = 'Git Browse',
            mode = { 'n', 'v' },
        },
        {
            '<leader>gg',
            function()
                Snacks.lazygit()
            end,
            desc = 'Lazygit',
        },
        {
            '<leader>un',
            function()
                Snacks.notifier.hide()
            end,
            desc = 'Dismiss All Notifications',
        },

        {
            ']]',
            function()
                Snacks.words.jump(vim.v.count1)
            end,
            desc = 'Next Reference',
            mode = { 'n', 't' },
        },
        {
            '[[',
            function()
                Snacks.words.jump(-vim.v.count1)
            end,
            desc = 'Prev Reference',
            mode = { 'n', 't' },
        },
        {
            '<leader>N',
            desc = 'Neovim News',
            function()
                Snacks.win {
                    file = vim.api.nvim_get_runtime_file('doc/news.txt', false)[1],
                    width = 0.6,
                    height = 0.6,
                    wo = {
                        spell = false,
                        wrap = false,
                        signcolumn = 'yes',
                        statuscolumn = ' ',
                        conceallevel = 3,
                    },
                }
            end,
        },
    },
    init = function()
        vim.api.nvim_create_autocmd('User', {
            pattern = 'VeryLazy',
            callback = function()
                -- Setup some globals for debugging (lazy-loaded)
                _G.dd = function(...)
                    Snacks.debug.inspect(...)
                end
                _G.bt = function()
                    Snacks.debug.backtrace()
                end
                vim.print = _G.dd -- Override print to use snacks for `:=` command

                -- Create some toggle mappings
                Snacks.toggle.option('spell', { name = 'Spelling' }):map '<leader>us'
                Snacks.toggle.option('wrap', { name = 'Wrap' }):map '<leader>uw'
                Snacks.toggle.option('relativenumber', { name = 'Relative Number' }):map '<leader>uL'
                Snacks.toggle.diagnostics():map '<leader>ud'
                Snacks.toggle.line_number():map '<leader>ul'
                Snacks.toggle.option('conceallevel', { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 }):map '<leader>uc'
                Snacks.toggle.treesitter():map '<leader>uT'
                Snacks.toggle.option('background', { off = 'light', on = 'dark', name = 'Dark Background' }):map '<leader>ub'
                Snacks.toggle.inlay_hints():map '<leader>uh'
                Snacks.toggle.indent():map '<leader>ug'
                Snacks.toggle.dim():map '<leader>uD'
            end,
        })
    end,
}
