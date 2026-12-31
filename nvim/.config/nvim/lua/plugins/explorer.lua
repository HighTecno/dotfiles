-- ─── Neo-tree (VSCode-style Explorer sidebar) ─────────────────────────────────
-- Persistent tree on the left, like VSCode's Explorer panel. Oil.nvim (tools.lua)
-- stays available for quick buffer-style file edits via '-' and <leader>E.
local ok, neotree = pcall(require, 'neo-tree')
if not ok then return end

neotree.setup({
  close_if_last_window = true,
  popup_border_style = 'rounded',
  enable_git_status = true,
  enable_diagnostics = true,
  default_component_configs = {
    indent = { with_expanders = true },
    git_status = {
      symbols = {
        added     = '',
        modified  = '',
        deleted   = '✖',
        renamed   = '󰁕',
        untracked = '',
        ignored   = '',
        unstaged  = '󰄱',
        staged    = '',
        conflict  = '',
      },
    },
  },
  window = {
    position = 'left',
    width = 32,
    mappings = {
      ['<space>'] = 'toggle_node',
      ['<CR>']    = 'open',
      ['<C-v>']   = 'open_vsplit',
      ['<C-x>']   = 'open_split',
      ['<C-t>']   = 'open_tabnew',
      ['a']       = 'add',
      ['d']       = 'delete',
      ['r']       = 'rename',
      ['c']       = 'copy',
      ['m']       = 'move',
      ['q']       = 'close_window',
      ['R']       = 'refresh',
      ['H']       = 'toggle_hidden',
      ['/']       = 'fuzzy_finder',
    },
  },
  filesystem = {
    follow_current_file = { enabled = true },
    use_libuv_file_watcher = true,
    hijack_netrw_behavior = 'open_default',
    filtered_items = {
      visible = false,
      hide_dotfiles = false,
      hide_gitignored = false,
    },
  },
  buffers = { follow_current_file = { enabled = true } },
})

local map = vim.keymap.set
-- '<leader>e' mirrors VSCode's mnemonic for "Explorer"; <C-b> mirrors VSCode's sidebar toggle.
map('n', '<leader>e', '<cmd>Neotree toggle<CR>',            { desc = 'Explorer (neo-tree)' })
map('n', '<C-b>',     '<cmd>Neotree toggle<CR>',            { desc = 'Toggle sidebar' })
map('n', '<leader>fE', '<cmd>Neotree reveal<CR>',           { desc = 'Reveal file in explorer' })
