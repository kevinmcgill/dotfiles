return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
      "nvim-treesitter/nvim-treesitter-context",
    },
    config = function()
      local ts = require("nvim-treesitter")

      -- Core parsers to ensure are installed (checked once at startup)
      local core_parsers = {
        "bash",
        "css",
        "diff",
        "git_config",
        "git_rebase",
        "gitcommit",
        "gitignore",
        "html",
        "javascript",
        "json",
        "lua",
        "luadoc",
        "make",
        "markdown",
        "python",
        "regex",
        "ruby",
        "scss",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "xml",
      }

      -- Only install parsers that are actually missing to avoid spawning
      -- unnecessary async processes on every startup. Check for both the
      -- parser binary AND highlight queries — stale .so files from a
      -- previous install location can trick inspect() into succeeding
      -- while the query files are absent, resulting in no highlighting.
      local missing = vim.tbl_filter(function(lang)
        local has_parser = pcall(vim.treesitter.language.inspect, lang)
        local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
        local has_queries = ok and query ~= nil
        return not has_parser or not has_queries
      end, core_parsers)

      if #missing > 0 then
        ts.install(missing)
      end

      local group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true })

      local ignore_filetypes = {
        "DiffviewFileHistory",
        "TelescopePrompt",
        "TelescopeResults",
        "checkhealth",
        "cmp_menu",
        "fidget",
        "lazy",
        "lazy_backdrop",
        "mason",
        "mason_backdrop",
        "neo-tree",
        "neo-tree-popup",
        "netrw",
        "oil",
        "qf",
        "snacks_win",
        "trouble",
        "csv",
        "tsv",
        -- ui2 message and cmdline buffers. ui2 highlights the cmdline itself.
        "cmd",
        "dialog",
        "msg",
        "pager",
        "directory",
      }

      -- Auto-install parsers and enable highlighting on FileType
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        desc = "Enable treesitter highlighting and indentation",
        callback = function(event)
          if vim.tbl_contains(ignore_filetypes, event.match) then
            return
          end

          local lang = vim.treesitter.language.get_lang(event.match) or event.match
          local buf = event.buf

          -- Start highlighting immediately (works if parser exists)
          pcall(vim.treesitter.start, buf, lang)

          -- Enable treesitter indentation
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

          -- Only install if the parser or its highlight queries are missing
          local has_parser = pcall(vim.treesitter.language.inspect, lang)
          local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
          local has_queries = ok and query ~= nil
          if not has_parser or not has_queries then
            ts.install({ lang })
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    config = function()
      require("treesitter-context").setup({
        enable = true, -- needs to be enabled explicitly
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    init = function()
      -- Disable entire built-in ftplugin mappings to avoid conflicts.
      -- See https://github.com/neovim/neovim/tree/master/runtime/ftplugin for built-in ftplugins.
      vim.g.no_plugin_maps = true

      -- Or, disable per filetype (add as you like)
      -- vim.g.no_python_maps = true
      -- vim.g.no_ruby_maps = true
      -- vim.g.no_rust_maps = true
      -- vim.g.no_go_maps = true
    end,
    config = function()
      -- configuration
      require("nvim-treesitter-textobjects").setup({
        select = {
          -- Automatically jump forward to textobj, similar to targets.vim
          lookahead = true,
          -- You can choose the select mode (default is charwise 'v')
          --
          -- Can also be a function which gets passed a table with the keys
          -- * query_string: eg '@function.inner'
          -- * method: eg 'v' or 'o'
          -- and should return the mode ('v', 'V', or '<c-v>') or a table
          -- mapping query_strings to modes.
          selection_modes = {
            ["@parameter.outer"] = "v", -- charwise
            ["@function.outer"] = "V",  -- linewise
            ["@class.outer"] = "<c-v>", -- blockwise
          },
          -- If you set this to `true` (default is `false`) then any textobject is
          -- extended to include preceding or succeeding whitespace. Succeeding
          -- whitespace has priority in order to act similarly to eg the built-in
          -- `ap`.
          --
          -- Can also be a function which gets passed a table with the keys
          -- * query_string: eg '@function.inner'
          -- * selection_mode: eg 'v'
          -- and should return true of false
          include_surrounding_whitespace = false,
        },
      })

      -- keymaps
      -- You can use the capture groups defined in `textobjects.scm`
      vim.keymap.set({ "x", "o" }, "ab", function()
        require("nvim-treesitter-textobjects.select").select_textobject("@block.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ib", function()
        require("nvim-treesitter-textobjects.select").select_textobject("@block.inner", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "am", function()
        require("nvim-treesitter-textobjects.select").select_textobject("@function.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "im", function()
        require("nvim-treesitter-textobjects.select").select_textobject("@function.inner", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ac", function()
        require("nvim-treesitter-textobjects.select").select_textobject("@class.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ic", function()
        require("nvim-treesitter-textobjects.select").select_textobject("@class.inner", "textobjects")
      end)
      -- You can also use captures from other query groups like `locals.scm`
      vim.keymap.set({ "x", "o" }, "as", function()
        require("nvim-treesitter-textobjects.select").select_textobject("@local.scope", "locals")
      end)
    end,
  },
}
