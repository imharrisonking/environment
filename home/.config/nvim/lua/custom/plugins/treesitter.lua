return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  opts = {
    -- Consumed below: the rewritten plugin no longer has ensure_installed.
    ensure_installed = {
      'vim', 'lua', 'vimdoc',
      'html', 'css', 'typescript', 'javascript', 'tsx', 'python', 'json', 'yaml',
      'markdown', 'markdown_inline', 'bash', 'c', 'cpp', 'diff', 'luadoc', 'query',
    },
  },
  config = function(_, opts)
    local treesitter = require('nvim-treesitter')
    treesitter.setup({})

    local function attach(buf)
      if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].buftype ~= '' then return end
      local ft = vim.bo[buf].filetype
      if ft == 'ruby' then vim.bo[buf].syntax = 'ruby' end
      local lang = vim.treesitter.language.get_lang(ft)
      if not lang then return end
      -- A parser may still be downloading, or this filetype may be unsupported.
      local ok = pcall(vim.treesitter.get_parser, buf, lang)
      if not ok then return end
      vim.treesitter.start(buf, lang)
      if ft ~= 'ruby' then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('EnvironmentTreesitter', { clear = true }),
      -- Apply after built-in ftplugins/indent files have set buffer options.
      callback = function(args)
        vim.schedule(function() attach(args.buf) end)
      end,
    })

    -- Limit compilation concurrency on small VPSes; attach already-open buffers
    -- after the first asynchronous install finishes (no restart required).
    treesitter.install(opts.ensure_installed, { max_jobs = 2 }):await(function(err, success)
      vim.schedule(function()
        if err or success == false then
          vim.notify('Treesitter parser installation failed; check :messages and :checkhealth nvim-treesitter', vim.log.levels.WARN)
        end
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do attach(buf) end
      end)
    end)
  end,
}
