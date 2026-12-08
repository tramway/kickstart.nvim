-- SECTION 1: FOUNDATION Core Neovim settings, leaders, options, basic keymaps, basic autocmds
do
  -- npm install -g @angular/language-server @fsouza/prettierd @johnnymorganz/stylua-bin emmet-ls eslint_d vscode-langservers-extracted jsonlint typescript
  -- brew install lua-language-server tree-sitter-cli hadolint

  vim.loader.enable() -- Enable faster startup by caching compiled Lua modules

  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  vim.g.have_nerd_font = true

  vim.o.termguicolors = true

  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.mouse = 'a'
  vim.o.showmode = false

  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end) -- Sync clipboard between OS and Neovim.

  vim.o.breakindent = true
  vim.o.undofile = true
  vim.o.ignorecase = true
  vim.o.smartcase = true
  vim.o.signcolumn = 'yes'
  vim.o.updatetime = 250
  vim.o.timeoutlen = 150
  vim.o.splitright = true
  vim.o.splitbelow = true
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  vim.o.inccommand = 'split'
  vim.o.cursorline = true
  vim.o.scrolloff = 10

  vim.o.confirm = true

  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = { current_line = true }, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function() vim.hl.on_yank() end,
  })

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  vim.keymap.set('n', '<leader>Q', '<cmd>qa<cr>', { desc = 'Quit All' })
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
end

-- SECTION 2: PLUGIN MANAGER INTRO vim.pack intro, build hooks
do
  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local stderr = result.stderr or ''
      local stdout = result.stdout or ''
      local output = stderr ~= '' and stderr or stdout
      if output == '' then output = 'No output from build command.' end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  --
  -- See `:help vim.pack-events`
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'LuaSnip' then
        if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then
          run_build(name, { 'make', 'install_jsregexp' }, ev.data.path)
        end
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

-- SECTION 3: UI / CORE UX PLUGINS
do
  vim.pack.add { 'https://github.com/NMAC427/guess-indent.nvim' }
  require('guess-indent').setup {}

  require 'kickstart.plugins.gitsigns' -- adds gitsigns recommended keymaps

  vim.pack.add { 'https://github.com/folke/which-key.nvim' }
  require('which-key').setup {
    delay = 100,
    icons = { mappings = vim.g.have_nerd_font },
    spec = {
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>d', group = '[D]ebug/Document' },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- Enable gitsigns recommended keymaps first
      { 'gr', group = 'LSP Actions', mode = { 'n' } },
      { '<leader>m', group = '[M]isc' },
      { '<leader>u', group = '[U]I' },
      { '<leader>r', group = '[R]efactor' },
    },
  }

  -- vim.cmd.colorscheme 'everforest'
  vim.o.background = 'light'
  vim.pack.add {
    'https://github.com/yorickpeterse/vim-paper',
    'https://github.com/shaunsingh/solarized.nvim',
    'https://github.com/kdheepak/monochrome.nvim',
    'https://github.com/neanias/everforest-nvim',
    'https://github.com/wtfox/jellybeans.nvim',
  }
  require('everforest').setup {
    background = 'soft',
    ui_contrast = 'high',
  }

  vim.o.background = 'light'
  -- vim.cmd 'colorscheme sepia'

  vim.pack.add { 'https://github.com/folke/todo-comments.nvim' }
  require('todo-comments').setup {}

  vim.pack.add { 'https://github.com/lukas-reineke/indent-blankline.nvim' }
  require('ibl').setup {
    indent = {
      char = '┊',
    },
  }

  vim.pack.add { 'https://github.com/windwp/nvim-autopairs' }
  require('nvim-autopairs').setup {}

  vim.pack.add { 'https://github.com/nvim-mini/mini.nvim' }
  if vim.g.have_nerd_font then
    require('mini.icons').setup()
    MiniIcons.mock_nvim_web_devicons() -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim)
  end
  require('mini.ai').setup {
    -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
    mappings = {
      around_next = 'aa',
      inside_next = 'ii',
    },
    n_lines = 500,
  }
  require('mini.surround').setup()

  local statusline = require 'mini.statusline'
  statusline.setup { use_icons = vim.g.have_nerd_font }
  statusline.section_location = function() return '%2l:%-2v' end

  vim.pack.add { 'https://github.com/j-hui/fidget.nvim' }
  require('fidget').setup {}

  vim.pack.add { 'https://github.com/rcarriga/nvim-notify' }
  vim.notify = require 'notify'

  vim.pack.add { 'https://github.com/folke/snacks.nvim' }
  require('snacks').setup {
    bigfile = {
      enabled = true,
    },
    input = {
      enabled = true,
    },
  }
end

-- SECTION 4: SEARCH & NAVIGATION Telescope setup, keymaps, LSP picker mappings
do
  vim.pack.add { 'https://github.com/ibhagwan/fzf-lua' }
  local kset = vim.keymap.set
  local default_opts = { noremap = true, silent = true }
  local function opts(extends)
    local tbl = extends or {}
    return vim.tbl_deep_extend('force', tbl, default_opts)
  end
  require('fzf-lua').setup {
    'border-fused',
    'telescope',
    keymap = {
      fzf = {
        ['alt-a'] = 'select-all+accept',
      },
    },
    defaults = {
      formatter = { 'path.filename_first', 999 },
    },
    winopts = {
      backdrop = 100,
      fullscreen = true,
    },
    fzf_colors = {
      ['gutter'] = '-1',
    },
    grep = {
      actions = {
        -- uncomment to enable '.gitignore' toggle for grep
        ['ctrl-r'] = { FzfLua.actions.toggle_ignore },
      },
    },
  }
  -- File navigation
  kset('n', '<leader>sf', '<cmd>FzfLua files<CR>', opts { desc = 'Find files' })
  kset('n', '<leader>sg', '<cmd>FzfLua live_grep<CR>', opts { desc = 'Grep files' })
  kset('n', '<leader>,', '<cmd>FzfLua buffers sort_mru=true sort_lastused=true<CR>', opts { desc = 'Buffers' })

  -- Search
  kset('n', '<leader>sj', '<cmd>FzfLua jumps<CR>', opts { desc = 'Jumps' })
  -- kset('n', '<leader>sr', function() FzfLua.resume() end, opts { desc = 'Resume search' })
  kset('n', '<leader>sw', '<cmd>FzfLua grep_cword<CR>', opts { desc = 'Grep word under cursor' })
  kset('n', '<leader>ss', '<cmd>FzfLua lsp_document_symbols<CR>', opts { desc = 'Document symbols' })
  kset('n', '<leader>sS', '<cmd>FzfLua lsp_workspace_symbols<CR>', opts { desc = 'Workspace symbols' })
  kset('n', '<leader>sd', '<cmd>FzfLua lsp_document_diagnostics<CR>', opts { desc = 'Document diagnostics' })
  kset('n', '<leader>sD', '<cmd>FzfLua lsp_workspace_diagnostics<CR>', opts { desc = 'Workspace diagnostics' })
  -- kset('n', '<leader>sq', gitsigns.setqflist, opts { desc = 'Show hunks in qf' })

  ---@type (string|vim.pack.Spec)[]
  local telescope_plugins = {
    'https://github.com/nvim-lua/plenary.nvim',
    'https://github.com/nvim-telescope/telescope.nvim',
    'https://github.com/nvim-telescope/telescope-ui-select.nvim',
  }
  vim.pack.add(telescope_plugins)

  local ignored_files = { './^.git/*', './node_modules/*', 'node_modules', '^node_modules/*', 'node_modules/*' }
  require('telescope').setup {
    defaults = {
      path_display = {
        filename_first = {
          reverse_directories = false,
        },
      },
      file_ignore_patterns = {},
    },
    pickers = {
      find_files = {
        hidden = true,
        file_ignore_patterns = ignored_files,
      },
      live_grep = {
        additional_args = function() return { '--hidden' } end,
        file_ignore_patterns = ignored_files,
      },
    },
    extensions = {
      -- TODO: find out why without this telescope is showing code action in "search" dialog, not in "smaller dropdown one"
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }
  pcall(require('telescope').load_extension, 'ui-select')

  local builtin = require 'telescope.builtin'
  local fzf = require 'fzf-lua'
  vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
  vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
  -- vim.keymap.set('n', '<leader>sf', fzf.files, { desc = '[S]earch by [G]rep' })
  -- vim.keymap.set('n', '<leader>sg', fzf.live_grep, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
  vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
  vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
  vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]ommands' })
  vim.keymap.set(
    'n',
    '<leader>s.',
    function() builtin.oldfiles { only_cwd = true } end,
    { desc = '[S]earch Recent Files ("." for repeat)' }
  )
  vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

  -- Add Telescope-based LSP pickers when an LSP attaches to a buffer.
  -- If you later switch picker plugins, this is where to update these mappings.
  -- Telescope merges results from all attached LSP clients (e.g. angularls + tsc)
  -- but doesn't dedupe them. Skip entries already seen at the same file:line:col.
  local function deduped(picker)
    return function()
      local make = require('telescope.make_entry').gen_from_quickfix {}
      local seen = {}
      picker {
        entry_maker = function(item)
          local key = item.filename .. ':' .. item.lnum .. ':' .. item.col
          if seen[key] then return nil end
          seen[key] = true
          return make(item)
        end,
      }
    end
  end

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
    callback = function(event)
      local buf = event.buf

      vim.keymap.set('n', 'grr', deduped(builtin.lsp_references), { buffer = buf, desc = '[G]oto [R]eferences' })
      vim.keymap.set('n', 'gri', deduped(builtin.lsp_implementations), { buffer = buf, desc = '[G]oto [I]mplementation' })
      -- To jump back, press <C-t>.
      vim.keymap.set('n', 'grd', deduped(builtin.lsp_definitions), { buffer = buf, desc = '[G]oto [D]efinition' })
      vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open Document Symbols' })
      vim.keymap.set(
        'n',
        'gW',
        builtin.lsp_dynamic_workspace_symbols,
        { buffer = buf, desc = 'Open Workspace Symbols' }
      )
      vim.keymap.set('n', 'grt', deduped(builtin.lsp_type_definitions), { buffer = buf, desc = '[G]oto [T]ype Definition' })
    end,
  })

  -- Override default behavior and theme when searching
  vim.keymap.set('n', '<leader>/', function()
    -- You can pass additional configuration to Telescope to change the theme, layout, etc.
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 10,
      previewer = false,
    })
  end, { desc = '[/] Fuzzily search in current buffer' })
  vim.keymap.set(
    'n',
    '<leader>s/',
    function()
      builtin.live_grep {
        grep_open_files = true,
        prompt_title = 'Live Grep in Open Files',
      }
    end,
    { desc = '[S]earch [/] in Open Files' }
  )
  vim.keymap.set(
    'n',
    '<leader>sn',
    function() builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true } end,
    { desc = '[S]earch [N]eovim files' }
  )

  -- vim.pack.add { 'https://github.com/MunifTanjim/nui.nvim' }
  vim.pack.add { 'https://github.com/stevearc/oil.nvim' }
  require('oil').setup {
    float = {
      border = 'single',
    },
  }
  vim.keymap.set('n', '<leader>-', '<cmd>Oil --float<CR>', { desc = 'Quit All' })

  vim.pack.add { 'https://github.com/smoka7/hop.nvim' }
  require('hop').setup {
    tag = '*', -- optional but strongly recommended
    keys = 'etovxqpdygfblzhckisuran',

    case_insensitive = false,
    uppercase_labels = true,
  }
  vim.keymap.set('n', '\\', function() require('hop').hint_words() end, { remap = true })

  vim.pack.add { 'https://github.com/folke/trouble.nvim' }
  vim.keymap.set('n', '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', { desc = 'Diagnostics (Trouble)' })
  vim.keymap.set(
    'n',
    '<leader>xX',
    '<cmd>Trouble diagnostics toggle filter.buf=0<cr>',
    { desc = 'Buffer Diagnostics (Trouble)' }
  )
  vim.keymap.set('n', '<leader>cs', '<cmd>Trouble symbols toggle focus=false<cr>', { desc = 'Symbols (Trouble)' })
  vim.keymap.set(
    'n',
    '<leader>cl',
    '<cmd>Trouble lsp toggle focus=false win.position=right<cr>',
    { desc = 'LSP Definitions / references / ... (Trouble)' }
  )
  vim.keymap.set('n', '<leader>xL', '<cmd>Trouble loclist toggle<cr>', { desc = 'Location List (Trouble)' })
  vim.keymap.set('n', '<leader>xQ', '<cmd>Trouble qflist toggle<cr>', { desc = 'Quickfix List (Trouble)' })
end

-- SECTION 5: LSP LSP keymaps, server configuration
do
  -- `:help lsp-vs-treesitter`
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
      map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      --    See `:help CursorHold` for information about when this is executed
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
          end,
        })
      end

      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map(
          '<leader>th',
          function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end,
          '[T]oggle Inlay [H]ints'
        )
      end
    end,
  })

  vim.pack.add {
    'https://github.com/neovim/nvim-lspconfig',
  }

  vim.lsp.enable 'angularls'
  vim.lsp.enable 'tsc'
  vim.lsp.enable 'cssls'
  vim.lsp.enable 'luals'
  vim.lsp.enable 'html'
  vim.lsp.enable 'emmetls'
  vim.lsp.enable 'hadolint'
end

-- SECTION 6: FORMATTING conform.nvim setup and keymap
do
  vim.pack.add { 'https://github.com/stevearc/conform.nvim' }
  require('conform').setup {
    notify_on_error = false,
    format_on_save = {
      timeout_ms = 1500,
    },
    default_format_opts = {
      lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
    },
    formatters_by_ft = {
      lua = { 'stylua' },
      htmlangular = { 'prettierd' },
      html = { 'prettierd' },
      angular = { 'prettierd' },
      typescript = { 'prettierd', 'eslint_d' },
    },
  }

  require('conform').formatters.eslint_d = function()
    local util = require 'conform.util'
    ---@type conform.FileFormatterConfig

    return {
      command = util.from_node_modules 'eslint_d',
      args = { '--flag', 'v10_config_lookup_from_file', '--fix-to-stdout', '--stdin', '--stdin-filename', '$FILENAME' },
      cwd = util.root_file { 'package.json' },
    }
  end

  vim.keymap.set(
    { 'n', 'v' },
    '<leader>f',
    function() require('conform').format { async = true } end,
    { desc = '[F]ormat buffer' }
  )
end

-- SECTION 7: AUTOCOMPLETE & SNIPPETS blink.cmp and luasnip setup
do
  vim.pack.add { { src = 'https://github.com/L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
  require('luasnip').setup {}

  vim.pack.add { 'https://github.com/rafamadriz/friendly-snippets' }
  require('luasnip.loaders.from_vscode').lazy_load()

  vim.pack.add {
    'https://github.com/benfowler/telescope-luasnip.nvim',
  }
  require('luasnip').setup {
    module = 'telescope._extensions.luasnip', -- if you wish to lazy-load
  }
  require('telescope').load_extension 'luasnip'

  -- [[ Autocomplete Engine ]]
  vim.pack.add { { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' } }
  require('blink.cmp').setup {
    keymap = {
      -- `:help ins-completion`
      preset = 'default', -- `:help blink-cmp-config-keymap`

      -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
      --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
    },

    appearance = {
      nerd_font_variant = 'mono',
    },

    completion = {
      -- By default, you may press `<c-space>` to show the documentation.
      -- Optionally, set `auto_show = true` to show the documentation after a delay.
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },

    sources = {
      default = { 'lsp', 'path', 'snippets' },
    },

    snippets = { preset = 'luasnip' },

    -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
    -- which automatically downloads a prebuilt binary when enabled.
    --
    -- By default, we use the Lua implementation instead, but you may enable
    -- the rust implementation via `'prefer_rust_with_warning'`
    --
    -- See `:help blink-cmp-config-fuzzy` for more information
    fuzzy = { implementation = 'lua' },

    -- Shows a signature help window while you type arguments for a function
    signature = { enabled = true },
  }
end

-- SECTION 8: TREESITTER Parser installation, syntax highlighting, folds, indentation
do
  vim.pack.add { { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' } } --  See `:help nvim-treesitter-intro`
  local parsers =
    { 'angular', 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if the buffer is valid (might not be after install completes)
    if not vim.api.nvim_buf_is_valid(buf) then return end

    if not vim.treesitter.language.add(language) then return end
    vim.treesitter.start(buf, language)

    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()' -- Enable treesitter based folds
    vim.wo.foldmethod = 'expr'
    vim.wo.foldlevel = 99

    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil
    if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- SECTION 9: OPTIONAL EXAMPLES / NEXT STEPS kickstart.plugins.* examples
do
  require 'custom.plugins.init'
  require 'kickstart.plugins.debug'
  require 'kickstart.plugins.lint'

  vim.pack.add { 'https://github.com/m4xshen/hardtime.nvim' }
  require('hardtime').setup {}

  vim.pack.add { 'https://github.com/sindrets/diffview.nvim' }
  vim.pack.add { 'https://github.com/NeogitOrg/neogit' }
  require('neogit').setup {
    dependencies = {
      'nvim-lua/plenary.nvim', -- required
      'sindrets/diffview.nvim', -- optional - Diff integration
      'nvim-telescope/telescope.nvim', -- optional
      -- "ibhagwan/fzf-lua",              -- optional
      -- "nvim-mini/mini.pick",           -- optional
      'folke/snacks.nvim', -- optional
    },
    opts = {
      disable_line_numbers = false,
      disable_relative_line_numbers = false,
    },
    integrations = {
      diffview = true, -- enable the diffview integration
    },
    diff_viewer = 'diffview',
  }
  vim.keymap.set('n', '<leader>gn', '<cmd>Neogit<CR>', { desc = 'Neogit' })

  -- { -- Copilot
  --   'CopilotC-Nvim/CopilotChat.nvim',
  --   dependencies = {
  --     { 'nvim-lua/plenary.nvim', branch = 'master' },
  --   },
  --   build = 'make tiktoken',
  --   opts = {
  --     -- See Configuration section for options
  --   },
  -- },
  -- TODO: Test this one
  -- Prettier QF window
  -- { 'kevinhwang91/nvim-bqf', ft = 'qf' },
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
