-- Neovim 0.12+ config. Plugins are managed by the built-in vim.pack;
-- versions are pinned in nvim-pack-lock.json (commit it). Update with
-- :lua vim.pack.update()

vim.g.mapleader = ','

-- Options ------------------------------------------------------------------

local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = 'yes'
o.cursorline = true
o.wrap = false
o.list = true
o.listchars = { tab = '▸ ', trail = '·', eol = '¬' }
o.tabstop = 2
o.shiftwidth = 2
o.softtabstop = 2
o.expandtab = true
o.ignorecase = true
o.smartcase = true
o.wildmode = 'list:longest,full'
o.undofile = true
o.completeopt = 'menuone,noselect,fuzzy,popup'

-- Plugins ------------------------------------------------------------------

vim.pack.add({
  'https://github.com/cocopon/iceberg.vim',
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/neovim/nvim-lspconfig', -- server configs for vim.lsp.enable
  'https://github.com/tpope/vim-fugitive',
  'https://github.com/tpope/vim-surround',
  'https://github.com/tpope/vim-vinegar',
})

vim.cmd.colorscheme('iceberg')
require('mini.pick').setup()
require('mini.diff').setup() -- git change markers in the sign column

-- Keymaps ------------------------------------------------------------------

local map = vim.keymap.set

map('n', '<C-p>', function() MiniPick.builtin.files() end, { desc = 'Find files' })
map('n', ';', function() MiniPick.builtin.buffers() end, { desc = 'Find buffers' })
map('n', '<C-g>', function() MiniPick.builtin.grep_live() end, { desc = 'Live grep' })
map('n', '<leader>G', '<cmd>Git<cr>', { desc = 'Git status' })
map('n', '<leader>ev', '<cmd>vsplit $MYVIMRC<cr>')

-- Esc clears search highlight (Enter is left alone so quickfix still works)
map('n', '<Esc>', '<cmd>nohlsearch<cr>')

-- Ctrl-hjkl moves between windows, from terminal mode too
for _, k in ipairs({ 'h', 'j', 'k', 'l' }) do
  map('n', '<C-' .. k .. '>', '<C-w>' .. k)
  map('t', '<C-' .. k .. '>', '<C-\\><C-n><C-w>' .. k)
end

-- Tab navigation
map('n', 'th', '<cmd>tabfirst<cr>')
map('n', 'tj', '<cmd>tabnext<cr>')
map('n', 'tk', '<cmd>tabprev<cr>')
map('n', 'tl', '<cmd>tablast<cr>')
map('n', 'tt', ':tabedit ')
map('n', 'tm', ':tabmove ')
map('n', 'td', '<cmd>tabclose<cr>')

-- Tab / Shift-Tab move through the completion menu
map('i', '<Tab>', function() return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>' end, { expr = true })
map('i', '<S-Tab>', function() return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>' end, { expr = true })

vim.api.nvim_create_user_command('W', 'write', {})

-- Autocommands -------------------------------------------------------------

local group = vim.api.nvim_create_augroup('config', { clear = true })
local au = function(event, opts)
  vim.api.nvim_create_autocmd(event, vim.tbl_extend('force', { group = group }, opts))
end

-- Restore cursor position, except in commit messages
au('BufReadPost', {
  callback = function(ev)
    if vim.bo[ev.buf].filetype:match('^git') then return end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Cursorline only in the active window
au('WinEnter', { command = 'setlocal cursorline' })
au('WinLeave', { command = 'setlocal nocursorline' })

-- Absolute numbers while inserting or unfocused, relative otherwise
au({ 'InsertEnter', 'FocusLost' }, { command = 'setlocal norelativenumber' })
au({ 'InsertLeave', 'FocusGained' }, {
  callback = function() if vim.wo.number then vim.wo.relativenumber = true end end,
})

au('TermOpen', { command = 'setlocal nonumber norelativenumber signcolumn=no' })
au('TextYankPost', { callback = function() vim.hl.on_yank() end })
au('QuickFixCmdPost', { pattern = '*grep*', command = 'cwindow' })

au('FileType', { pattern = { 'markdown', 'text' }, command = 'setlocal wrap linebreak textwidth=72 nolist spell' })
au('FileType', { pattern = 'gitcommit', command = 'setlocal spell' })
au('FileType', { pattern = { 'c', 'objc', 'erlang' }, command = 'setlocal shiftwidth=4 tabstop=4 softtabstop=4' })
au('FileType', { pattern = 'go', command = 'setlocal shiftwidth=8 tabstop=8 softtabstop=8 noexpandtab' })

-- LSP ----------------------------------------------------------------------
-- Defaults from Neovim: K hover, grn rename, gra code action, grr references,
-- gri implementation, gO symbols, [d ]d diagnostics, <C-]> definition.

vim.lsp.config('lua_ls', {
  settings = { Lua = { workspace = { library = { vim.env.VIMRUNTIME } } } },
})

-- Only enable servers that are installed
for server, bin in pairs({
  gopls = 'gopls',
  ts_ls = 'typescript-language-server',
  rust_analyzer = 'rust-analyzer',
  lua_ls = 'lua-language-server',
}) do
  if vim.fn.executable(bin) == 1 then vim.lsp.enable(server) end
end

vim.diagnostic.config({ virtual_text = true })

au('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    map('n', 'gd', vim.lsp.buf.definition, { buffer = ev.buf })

    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    -- Format on save
    if client:supports_method('textDocument/formatting') then
      au('BufWritePre', {
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end
  end,
})
