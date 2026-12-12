-- Experimental message and cmdline UI (Nvim 0.12). No "Press ENTER" prompts; `g<` opens the message pager. See `:help ui2`.
-- Enable first, so that startup messages also use it.
require("vim._core.ui2").enable()

-- neo-tree owns directory buffers (see plugins/neo-tree.lua).
-- Do not load netrw or the built-in "dir" browser (Nvim 0.13), so they do not compete. See `:help dir`.
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_nvim_dir_plugin = 1

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("options")
require("keymaps")
require("filetypes")
require("lazy").setup("plugins")
require("packs") -- built-in optional packages, must load after lazy
require("lsp")
require("diagnostics")
