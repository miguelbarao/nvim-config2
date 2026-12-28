-- nvim-dap configuration for C and Rust
--
-- Uses the debug adapter built into gdb >= 14 (must have python support).
--   Ubuntu:  apt install gdb
--   FreeBSD: pkg install gdb
-- `rust-gdb` is installed by rustup and adds pretty printers for rust types.
-- Compile C programs with `-g`; `cargo build` includes debug info by default.

local dap = require('dap')
local utils = require('dap.utils')

dap.adapters.gdb = {
  type = 'executable',
  command = 'gdb',
  args = { '--quiet', '--interpreter=dap' },
}
dap.adapters.rust_gdb = {
  type = 'executable',
  command = 'rust-gdb',
  args = { '--quiet', '--interpreter=dap' },
}

-- choose an executable below the current directory
local function c_program()
  return utils.pick_file({
    filter = function(path)
      return not path:find('/%.git/') and not path:find('%.so[%.%d]*$')
    end,
  })
end

-- choose an executable from target/debug, skipping build artifacts
local function rust_program()
  local root = vim.fs.root(0, 'Cargo.lock') or vim.fs.root(0, 'Cargo.toml') or vim.fn.getcwd()
  local target = root .. '/target/debug'
  if not vim.uv.fs_stat(target) then
    vim.notify('No target/debug directory. Run `cargo build` first.', vim.log.levels.WARN)
    return dap.ABORT
  end
  return utils.pick_file({
    path = target,
    filter = function(path)
      return not path:find('/target/debug/deps/') and not path:find('/target/debug/build/')
        and not path:find('/target/debug/incremental/') and not path:find('%.so$')
    end,
  })
end

local function ask_args()
  return utils.splitstr(vim.fn.input('Arguments: '))
end

local function configurations(adapter, program)
  return {
    { name = 'Launch', type = adapter, request = 'launch', program = program, cwd = '${workspaceFolder}' },
    { name = 'Launch with arguments', type = adapter, request = 'launch', program = program,
      args = ask_args, cwd = '${workspaceFolder}' },
  }
end

dap.configurations.c = configurations('gdb', c_program)
dap.configurations.rust = configurations('rust_gdb', rust_program)

-- keymaps: <Leader>d...
local function map(lhs, rhs, desc)
  vim.keymap.set('n', '<Leader>d' .. lhs, rhs, { silent = true, desc = 'Debug: ' .. desc })
end
map('b', dap.toggle_breakpoint, 'toggle breakpoint')
map('B', function()
  local condition = vim.fn.input('Breakpoint condition: ')
  if condition ~= '' then dap.set_breakpoint(condition) end
end, 'conditional breakpoint')
map('c', dap.continue, 'start / continue')
map('C', dap.run_to_cursor, 'run to cursor')
map('n', dap.step_over, 'step over (next)')
map('i', dap.step_into, 'step into')
map('o', dap.step_out, 'step out')
map('r', dap.repl.toggle, 'toggle REPL')
map('h', require('dap.ui.widgets').hover, 'show value under cursor')
map('s', function()
  local widgets = require('dap.ui.widgets')
  widgets.centered_float(widgets.scopes)
end, 'show variables')
map('q', dap.terminate, 'terminate')
