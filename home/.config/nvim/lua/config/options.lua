vim.g.loaded_netrw = 1 -- disable netrw
vim.g.loaded_netrwPlugin = 1 --  disable netrw

vim.opt.incsearch = true -- make search act like search in modern browsers
vim.opt.backup = false -- creates a backup file

-- Use OSC 52 on headless Linux (e.g. remote Rex/SSH without X11/Wayland/tmux),
-- since Neovim skips auto-enabling it when 'clipboard' is set.
-- Requires Rex Settings -> Terminal -> Permissions -> Clipboard read access = Allow for `p`.
local has_local_clipboard = vim.fn.has('mac') == 1
    or vim.fn.has('win32') == 1
    or vim.fn.has('wsl') == 1
    or (vim.env.WAYLAND_DISPLAY or '') ~= ''
    or (vim.env.DISPLAY or '') ~= ''
    or (vim.env.TMUX or '') ~= ''

if not has_local_clipboard and not vim.g.clipboard then
    local ok, osc52 = pcall(require, 'vim.ui.clipboard.osc52')
    if ok then
        local copy = osc52.copy('+')
        local paste = osc52.paste('+')

        vim.g.clipboard = {
            name = 'OSC 52',
            copy = { ['+'] = copy, ['*'] = copy },
            paste = { ['+'] = paste, ['*'] = paste },
        }
    end
end

vim.opt.clipboard = 'unnamedplus' -- allows neovim to access the system clipboard
vim.opt.cmdheight = 1 -- more space in the neovim command line for displaying messages
vim.opt.completeopt = { 'menu', 'menuone', 'noselect' } -- mostly just for cmp
vim.opt.conceallevel = 0 -- so that `` is visible in markdown files
vim.opt.fileencoding = 'utf-8' -- the encoding written to a file
vim.opt.hlsearch = true -- highlight all matches on previous search pattern
vim.opt.ignorecase = true -- ignore case in search patterns
vim.opt.mouse = 'a' -- allow the mouse to be used in neovim
vim.opt.pumheight = 10 -- pop up menu height
vim.opt.showmode = true -- we don't need to see things like -- INSERT -- anymore
vim.opt.showtabline = 0 -- always show tabs
vim.opt.smartcase = true -- smart case
vim.opt.smartindent = true -- make indenting smarter again
vim.opt.splitbelow = true -- force all horizontal splits to go below current window
vim.opt.splitright = true -- force all vertical splits to go to the right of current window
vim.opt.swapfile = false -- creates a swapfile
vim.opt.termguicolors = true -- set term gui colors (most terminals support this)
vim.opt.timeoutlen = 300 -- time to wait for a mapped sequence to complete (in milliseconds)
vim.opt.undofile = true -- enable persistent undo
vim.opt.undodir = vim.fn.stdpath 'data' .. '/undo' -- set an undo directory
vim.opt.updatetime = 800 -- faster completion (4000ms default), reduced from 300 to lower LSP load
vim.opt.writebackup = false -- if a file is being edited by another program (or was written to file while editing with another program), it is not allowed to be edited
vim.opt.expandtab = true -- convert tabs to spaces
vim.opt.shiftwidth = 4 -- the number of spaces inserted for each indentation
vim.opt.cursorline = true -- highlight the current line
vim.opt.number = true -- set numbered lines
vim.opt.breakindent = true -- wrap lines with indent
vim.opt.relativenumber = true -- set relative numbered lines
vim.opt.numberwidth = 6 -- set number column width for more spacing
vim.opt.signcolumn = 'yes:1' --  show the sign column, otherwise it would shift the text each time
vim.opt.wrap = false -- display lines as one long line
-- vim.opt.scrolloff = 8                                   -- Makes sure there are always eight lines of context
-- vim.opt.sidescrolloff = 8                               -- Makes sure there are always eight lines of context
vim.opt.showcmd = false -- Don't show the command in the last line
vim.opt.ruler = true -- Don't show the ruler
vim.opt.guifont = 'monospace:h17' -- the font used in graphical neovim applications
vim.opt.title = true -- set the title of window to the value of the titlestring
vim.opt.confirm = true -- confirm to save changes before exiting modified buffer
vim.opt.fillchars = { eob = ' ' } -- change the character at the end of buffer
-- vim.opt.winborder = "rounded" -- solid
-- vim.opt.winborder = 'single' -- https://neovim.io/doc/user/options.html#'winborder'

-- vim.opt.guicursor = ""                          -- set the cursor to be a vertical bar

-- vim.opt.cursorlineopt = "number"              -- set the cursorline
-- vim.opt.laststatus = 0 -- Always display the status line

vim.filetype.add {
    extension = {
        env = 'dotenv',
    },
    filename = {
        ['.env'] = 'dotenv',
        ['env'] = 'dotenv',
    },
    pattern = {
        ['[jt]sconfig.*.json'] = 'jsonc',
        ['%.env%.[%w_.-]+'] = 'dotenv',
    },
}

-- Set LSP log level to reduce log verbosity (prevents huge log files)
-- Available levels: TRACE, DEBUG, INFO, WARN, ERROR, OFF
vim.lsp.log.set_level('WARN')

-- Rotate LSP log when it exceeds 5MB to prevent disk/memory bloat
vim.api.nvim_create_autocmd('VimLeavePre', {
  callback = function()
    local lsp_log = vim.fn.stdpath('state') .. '/lsp.log'
    if vim.fn.filereadable(lsp_log) == 1 then
      local size = vim.fn.getfsize(lsp_log)
      if size > 5 * 1024 * 1024 then -- 5MB
        vim.fn.writefile({}, lsp_log) -- Truncate log file
      end
    end
  end,
  desc = 'Rotate large LSP log on exit',
})
