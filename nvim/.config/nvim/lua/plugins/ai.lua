-- ─── Claude Code (integrated AI chat) ─────────────────────────────────────────
-- Uses the `claude` CLI already authenticated on this machine (Claude Pro login,
-- no separate API key needed). Implements the same WebSocket/MCP protocol as
-- Anthropic's official VS Code extension: sidebar chat, selection context,
-- native diff review for proposed edits.
pcall(function() require('snacks').setup({}) end)

local ok, claudecode = pcall(require, 'claudecode')
if not ok then return end

claudecode.setup({
  terminal = {
    split_side = 'right',
    split_width_percentage = 0.35,
    provider = 'snacks',
  },
  diff_opts = {
    open_in_new_tab = false,
  },
})

local map = vim.keymap.set
map('n', '<leader>ac', '<cmd>ClaudeCode<CR>',            { desc = 'Toggle Claude chat' })
map('n', '<leader>af', '<cmd>ClaudeCodeFocus<CR>',       { desc = 'Focus Claude chat' })
map('n', '<leader>am', '<cmd>ClaudeCodeSelectModel<CR>', { desc = 'Select Claude model' })
map('n', '<leader>ab', '<cmd>ClaudeCodeAdd %<CR>',       { desc = 'Add buffer to context' })
map('v', '<leader>as', '<cmd>ClaudeCodeSend<CR>',        { desc = 'Send selection to Claude' })
map('n', '<leader>aa', '<cmd>ClaudeCodeDiffAccept<CR>',  { desc = 'Accept Claude diff' })
map('n', '<leader>ad', '<cmd>ClaudeCodeDiffDeny<CR>',    { desc = 'Reject Claude diff' })
map('n', '<leader>aq', '<cmd>ClaudeCodeStop<CR>',        { desc = 'Stop Claude' })

map('n', '<leader>as', function()
  local ft = vim.bo.filetype
  if ft == 'neo-tree' or ft == 'NvimTree' then
    vim.cmd('ClaudeCodeTreeAdd')
  end
end, { desc = 'Add file (from explorer)' })
