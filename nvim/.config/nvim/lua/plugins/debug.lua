-- ─── nvim-dap + dap-ui (VSCode-style Run & Debug panel) ───────────────────────
local dap_ok, dap = pcall(require, 'dap')
if not dap_ok then return end

local dapui_ok, dapui = pcall(require, 'dapui')

-- ─── mason-nvim-dap: auto-install & auto-register common debug adapters ───────
local mason_dap_ok, mason_dap = pcall(require, 'mason-nvim-dap')
if mason_dap_ok then
  mason_dap.setup({
    ensure_installed = { 'python', 'codelldb', 'js' },
    automatic_installation = true,
    handlers = {}, -- default handler registers each adapter with nvim-dap
  })
end

-- ─── dap-ui ────────────────────────────────────────────────────────────────────
if dapui_ok then
  dapui.setup({
    icons = { expanded = '▾', collapsed = '▸', current_frame = '▸' },
    controls = {
      icons = {
        pause = '', play = '', step_into = '', step_over = '',
        step_out = '', step_back = '', run_last = '', terminate = '',
        disconnect = '',
      },
    },
    layouts = {
      {
        elements = {
          { id = 'scopes', size = 0.35 },
          { id = 'breakpoints', size = 0.20 },
          { id = 'stacks', size = 0.20 },
          { id = 'watches', size = 0.25 },
        },
        position = 'left',
        size = 40,
      },
      {
        elements = { { id = 'repl', size = 0.5 }, { id = 'console', size = 0.5 } },
        position = 'bottom',
        size = 12,
      },
    },
  })

  dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end
  dap.listeners.before.event_terminated['dapui_config'] = function() dapui.close() end
  dap.listeners.before.event_exited['dapui_config'] = function() dapui.close() end
end

pcall(function()
  require('nvim-dap-virtual-text').setup({ commented = true })
end)

-- ─── Signs ──────────────────────────────────────────────────────────────────
vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DiagnosticWarn' })
vim.fn.sign_define('DapLogPoint', { text = '◆', texthl = 'DiagnosticInfo' })
vim.fn.sign_define('DapStopped', { text = '▶', texthl = 'DiagnosticOk', linehl = 'CursorLine' })
vim.fn.sign_define('DapBreakpointRejected', { text = '○', texthl = 'DiagnosticError' })

-- ─── Keymaps (VSCode Run & Debug bindings) ────────────────────────────────────
local map = vim.keymap.set
map('n', '<F5>',       function() dap.continue() end,          { desc = 'Debug: Start/Continue' })
map('n', '<S-F5>',     function() dap.terminate() end,          { desc = 'Debug: Stop' })
map('n', '<F9>',       function() dap.toggle_breakpoint() end,  { desc = 'Debug: Toggle breakpoint' })
map('n', '<F10>',      function() dap.step_over() end,          { desc = 'Debug: Step over' })
map('n', '<F11>',      function() dap.step_into() end,          { desc = 'Debug: Step into' })
map('n', '<S-F11>',    function() dap.step_out() end,           { desc = 'Debug: Step out' })

map('n', '<leader>db', function() dap.toggle_breakpoint() end, { desc = 'Toggle breakpoint' })
map('n', '<leader>dB', function()
  dap.set_breakpoint(vim.fn.input('Condition: '))
end, { desc = 'Conditional breakpoint' })
map('n', '<leader>dc', function() dap.continue() end,           { desc = 'Continue' })
map('n', '<leader>di', function() dap.step_into() end,          { desc = 'Step into' })
map('n', '<leader>do', function() dap.step_over() end,          { desc = 'Step over' })
map('n', '<leader>dO', function() dap.step_out() end,           { desc = 'Step out' })
map('n', '<leader>dt', function() dap.terminate() end,          { desc = 'Terminate' })
map('n', '<leader>dr', function() dap.repl.toggle() end,        { desc = 'Toggle REPL' })
map('n', '<leader>dl', function() dap.run_last() end,           { desc = 'Run last' })
if dapui_ok then
  map('n', '<leader>du', function() dapui.toggle() end,         { desc = 'Toggle debug UI' })
  map('n', '<leader>de', function() dapui.eval() end,           { desc = 'Eval expression' })
  map('v', '<leader>de', function() dapui.eval() end,           { desc = 'Eval selection' })
end
