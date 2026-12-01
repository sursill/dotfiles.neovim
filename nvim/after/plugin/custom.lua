-- This is the custom lua config file that is not taken from any pre set config file.
-- Write additional config/ packages here that

local map = vim.api.nvim_set_keymap

-- Set LoC to be relative and show current line number
vim.opt.number = true
vim.opt.relativenumber = true

-- Add colorcolumn
-- vim.opt.colorcolumn = "80"

-- Set default tab value to be 4(?) spaces
-- @deprecated The following is already taken care of tpope/vim-sleuth
--
-- vim.opt.tabstop = 8
-- vim.opt.softtabstop = 8
-- vim.opt.expandtab = true
-- vim.opt.shiftwidth = 4
-- vim.opt.smarttab = true

-- Make shift round to the nearest tab stop
vim.opt.shiftround = true

vim.opt.virtualedit = 'block'
vim.opt.backupcopy = 'yes'

-- Make navigation keys treat wrapped lines as separate lines
map('n', 'j', "v:count == 0 ? 'gj' : 'j'", { noremap = true, silent = false, expr = true })
map('n', 'k', "v:count == 0 ? 'gk' : 'k'", { noremap = true, silent = false, expr = true })
map('n', '<C-P>', ':Format<CR>', { noremap = true, silent = false })

vim.keymap.set(
  'n',
  '<leader>ol',
  function() require("nvim-navbuddy").open() end,
  {
    noremap = true,
    silent = false,
    desc = '[ol] Open list of variables and functions',
  }
)

vim.keymap.set(
  'n',
  '<leader>gbl',
  ':Git blame -w<CR>',
  {
    noremap = false,
    silent = false,
    desc = '[gbl] Git blame the current line',
  }
)

-- Yank entire buffer
vim.keymap.set("n", "<leader>Y", ":%y+<CR>", { desc = 'Copy Entire Buffer' })

-- Put text from default register to a new line
vim.keymap.set("n", "gp", ":pu<CR>")
vim.keymap.set("n", "gP", ":pu!<CR>")

-- Taken from Jess Archer
-- https://github.com/jessarcher/dotfiles/blob/master/nvim/lua/user/keymaps.lua

-- Paste replace selection without copying it
vim.keymap.set('v', 'p', '"_dP')

-- Add common end character
vim.keymap.set("n", ";;", "A;<Esc>")
vim.keymap.set("n", ",,", "A,<Esc>")
-- vim.keymap.set("i", ";;", "<Esc>A;<Esc>")
-- vim.keymap.set("i", ",,", "<Esc>A,<Esc>")

-- Resize windows with arrows
vim.keymap.set("n", "<C-Up>", ":resize +2<CR>")
vim.keymap.set("n", "<C-Down>", ":resize -2<CR>")
vim.keymap.set("n", "<C-Left>", ":vertical resize -2<CR>")
vim.keymap.set("n", "<C-Right>", ":vertical resize +2<CR>")

local function copy_relative_path(from_git_root)
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= '' or path == '' or path:match('^%a[%w+.-]*://') or vim.fn.isdirectory(path) == 1 then
    vim.notify('Current buffer is not a file', vim.log.levels.WARN)
    return
  end

  local base = vim.fn.getcwd()
  if from_git_root then
    base = vim.fs.root(vim.fs.dirname(path), '.git')
    if not base then
      vim.notify('No Git root for current file', vim.log.levels.WARN)
      return
    end
  end

  path = vim.fs.normalize(path, { expand_env = false })
  base = vim.fs.normalize(base, { expand_env = false })
  local upward = ''
  while true do
    local prefix = vim.endswith(base, '/') and base or base .. '/'
    if vim.startswith(path, prefix) then
      vim.fn.setreg('+', upward .. path:sub(#prefix + 1))
      return
    end
    local parent = vim.fs.dirname(base)
    if parent == base then
      vim.notify('Paths have no common root', vim.log.levels.WARN)
      return
    end
    base = parent
    upward = upward .. '../'
  end
end

vim.keymap.set(
  "n",
  "<leader>dr",
  function () copy_relative_path(false) end,
  { desc = 'Copy [D]ocument path [R]elative to cwd' }
)

vim.keymap.set(
  "n",
  "<leader>dg",
  function () copy_relative_path(true) end,
  { desc = 'Copy [D]ocument path relative to [G]it root' }
)

-- Copy current buffer absolute path
vim.keymap.set(
  "n",
  "<leader>da",
  function () vim.fn.setreg('+', vim.fn.expand('%:p')) end,
  { desc = 'Copy [D]ocument [A]bsolute path' }
)

-- Unmap the arrow keys to force learning and using Vim navigation keys
local newbieCrutches = true

if not newbieCrutches then
  for _, mode in pairs({'n', 'i', 'v', 'x'}) do
    for _, key in pairs({ '<Up>', '<Down>', '<Left>', '<Right>' }) do
      map(mode, key, '<Nop>', {})
    end
  end
end

-- Go to last location when opening a buffer
local JumpToLastKnownPositionOnBufferRead = vim.api.nvim_create_augroup("JumpToLastKnownPositionOnBufferRead", { clear = true })
vim.api.nvim_create_autocmd(
  'BufReadPost',
  {
    command = [[if line("'\"") > 1 && line("'\"") <= line("$") | execute "normal! g`\"" | endif]],
    group = JumpToLastKnownPositionOnBufferRead
  }
)

-- Restore cursor to | upon exiting nvim
-- @todo Checkout alacritty Vim option on its config. This might be an alacritty only issue
local RestoreCursorShapeOnExit = vim.api.nvim_create_augroup("RestoreCursorShapeOnExit", { clear = true })
vim.api.nvim_create_autocmd(
  'VimLeave',
  {
    command = [[ set guicursor=a:ver25 ]],
    group = RestoreCursorShapeOnExit
  }
)

-- Override filetypes
vim.filetype.add({
  extension = {
    tf = "terraform"
  }
})
