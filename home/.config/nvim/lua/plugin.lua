local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  -- Clone lazy.nvim at the commit lazy-lock.json pins. The first start
  -- installs the missing plugins and rewrites the lockfile with lazy.nvim's
  -- current commit, before `Lazy restore` can read the pin, so a clone of a
  -- moving branch would silently replace the pinned commit on a fresh machine.
  local lockfile = vim.fn.stdpath('config') .. '/lazy-lock.json'
  local ok, lock = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(lockfile), '\n'))
  end)
  local pin = ok and type(lock) == 'table' and lock['lazy.nvim'] or nil
  vim.fn.system({ 'git', 'clone', '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git', lazypath })
  if pin and pin.commit then
    vim.fn.system({ 'git', '-C', lazypath, 'checkout', '--quiet', pin.commit })
  end
end
vim.opt.rtp:prepend(lazypath)
require('lazy').setup('plugins')
