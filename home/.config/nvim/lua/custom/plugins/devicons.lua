return {
    'nvim-tree/nvim-web-devicons',
    lazy = false, -- Load immediately to ensure other plugins can use it
    priority = 1000, -- Load early
    config = function()
        local icons = require 'config.icons'

        require('nvim-web-devicons').setup {
            override_by_extension = {
                -- Python files
                py = {
                    icon = icons.languages.Python,
                    color = '#51a0cf',
                    cterm_color = '226',
                    name = 'Python',
                },

                -- React/JSX files
                jsx = {
                    icon = icons.languages.React,
                    color = '#7DAFA4',
                    cterm_color = '117',
                    name = 'ReactJSX',
                },

                -- React/TSX files
                tsx = {
                    icon = icons.languages.React,
                    color = '#7DAFA4',
                    cterm_color = '117',
                    name = 'TypeScriptTSX',
                },

                -- TypeScript files
                ts = {
                    icon = icons.languages.TypeScript,
                    color = '#7DAFA4',
                    cterm_color = '67',
                    name = 'TypeScript',
                },

                -- JavaScript files
                js = {
                    icon = icons.languages.JavaScript,
                    color = '#E2A346',
                    cterm_color = '220',
                    name = 'JavaScript',
                },

                -- C++ files
                cpp = {
                    icon = icons.languages.Cpp,
                    color = '#7DAFA4',
                    cterm_color = '204',
                    name = 'CPlusPlus',
                },

                -- Markdown files
                md = {
                    icon = icons.languages.Markdown,
                    color = '#519aba',
                    cterm_color = '67',
                    name = 'Markdown',
                },
                markdown = {
                    icon = icons.languages.Markdown,
                    color = '#519aba',
                    cterm_color = '67',
                    name = 'MarkdownLong',
                },
                mdx = {
                    icon = icons.languages.Markdown,
                    color = '#519aba',
                    cterm_color = '67',
                    name = 'MarkdownMdx',
                },
            },
            -- Globally show colors
            color_icons = true,
            -- Globally enable default icons (will use defaults if nothing specified)
            default = true,
            -- Add strict mode to prevent invalid highlight groups
            strict = true,
        }
    end,
}
