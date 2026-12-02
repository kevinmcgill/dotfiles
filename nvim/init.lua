-- Experimental message and cmdline UI (Nvim 0.12). No "Press ENTER" prompts; `g<` opens the message pager. See `:help ui2`.
-- Enable first, so that startup messages also use it.
require("vim._core.ui2").enable()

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
