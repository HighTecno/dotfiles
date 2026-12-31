-- ─── neotest (VSCode-style Testing panel) ─────────────────────────────────────
local ok, neotest = pcall(require, 'neotest')
if not ok then return end

local function adapter(name, opts)
  local aok, mod = pcall(require, name)
  if not aok then return nil end
  return opts and mod(opts) or mod
end

local adapters = {}
for _, a in ipairs({
  { 'neotest-python' },
  { 'neotest-plenary' },
  { 'neotest-rust' },
  { 'neotest-jest', { jestCommand = 'npx jest' } },
}) do
  local m = adapter(a[1], a[2])
  if m then table.insert(adapters, m) end
end

neotest.setup({
  adapters = adapters,
  discovery = { enabled = true },
  icons = {
    passed = '', failed = '', running = '', skipped = '',
    unknown = '', notify = '', watching = '',
  },
  status = { virtual_text = true },
  output = { open_on_run = true },
})

local map = vim.keymap.set
map('n', '<leader>Tt', function() neotest.run.run() end,                       { desc = 'Run nearest test' })
map('n', '<leader>Tf', function() neotest.run.run(vim.fn.expand('%')) end,     { desc = 'Run file' })
map('n', '<leader>Ta', function() neotest.run.run(vim.fn.getcwd()) end,        { desc = 'Run all tests' })
map('n', '<leader>Td', function() neotest.run.run({ strategy = 'dap' }) end,   { desc = 'Debug nearest test' })
map('n', '<leader>Ts', function() neotest.run.stop() end,                      { desc = 'Stop test' })
map('n', '<leader>TT', function() neotest.summary.toggle() end,                { desc = 'Toggle test summary' })
map('n', '<leader>To', function() neotest.output.open({ enter = true }) end,   { desc = 'Show test output' })
map('n', '<leader>TO', function() neotest.output_panel.toggle() end,           { desc = 'Toggle output panel' })
map('n', ']T', function() neotest.jump.next({ status = 'failed' }) end,        { desc = 'Next failed test' })
map('n', '[T', function() neotest.jump.prev({ status = 'failed' }) end,        { desc = 'Prev failed test' })
