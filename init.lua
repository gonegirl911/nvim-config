vim.loader.enable()

require("vim._core.ui2").enable()

-- options
do
  vim.g.mapleader = " "
  vim.g.maplocalleader = "\\"

  vim.o.showmode = false

  vim.o.wildignore = ".DS_Store"

  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.signcolumn = "yes"

  vim.o.list = true
  vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

  vim.o.wrap = false

  vim.o.foldlevelstart = 99
  vim.o.foldlevel = 99
  vim.o.foldopen = "mark,percent,quickfix,tag,undo"

  vim.o.expandtab = true
  vim.o.shiftwidth = 4
  vim.o.tabstop = 4

  vim.o.ignorecase = true
  vim.o.smartcase = true

  vim.o.splitright = true
  vim.o.splitbelow = true

  vim.opt.diffopt:append("algorithm:histogram")

  vim.o.undofile = true
  vim.o.swapfile = false

  vim.o.confirm = true
end

local function gh(repo)
  return "https://github.com/" .. repo
end

-- plugin autocommands
do
  vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("plugin-update", {}),
    callback = function(ev)
      if ev.data.kind ~= "update" then
        return
      end

      if ev.data.spec.name == "nvim-treesitter" then
        if not ev.data.active then
          vim.cmd.packadd("nvim-treesitter")
        end
        vim.cmd("TSUpdate")
      end
    end,
  })
end

-- base plugins
do
  vim.pack.add({ gh("nvim-mini/mini.nvim") })

  -- hardtime.nvim
  vim.pack.add({ gh("MunifTanjim/nui.nvim") })
end

-- color schemes
do
  vim.pack.add({ gh("navarasu/onedark.nvim") })
  require("onedark").setup({ style = "darker" })

  vim.cmd.colorscheme("onedark")
end

-- keymaps
do
  local map = vim.keymap.set

  vim.pack.add({ gh("m4xshen/hardtime.nvim") })
  require("hardtime").setup()

  vim.pack.add({ gh("folke/which-key.nvim") })
  require("which-key").setup()
  map("n", "<leader>?", function()
    require("which-key").show({ global = true })
  end, { desc = "Show available keybindings" })

  map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

  vim.g.tmux_navigator_no_mappings = 1
  vim.pack.add({ gh("christoomey/vim-tmux-navigator") })
  map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Move focus to left window/pane" })
  map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Move focus to right window/pane" })
  map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Move focus to lower window/pane" })
  map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Move focus to upper window/pane" })
  map("n", "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", { desc = "Move focus to previous window/pane" })

  map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
end

-- UX / UI
do
  require("mini.icons").setup()
  MiniIcons.mock_nvim_web_devicons()

  require("mini.statusline").setup()

  vim.pack.add({ gh("j-hui/fidget.nvim") })
  require("fidget").setup({})

  vim.pack.add({ gh("lukas-reineke/indent-blankline.nvim") })
  require("ibl").setup({
    scope = { show_start = false, show_end = false },
  })

  vim.pack.add({ gh("HiPhish/rainbow-delimiters.nvim") })

  vim.pack.add({ gh("chrisgrieser/nvim-origami") })
  require("origami").setup({
    foldKeymaps = { setup = false },
    autoFold = {
      kinds = { "imports" },
    },
  })

  vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("highlight-yank", {}),
    callback = function()
      vim.hl.hl_op({
        higroup = "Visual",
      })
    end,
  })

  vim.diagnostic.config({
    severity_sort = true,
    float = { source = "if_many" },
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
      end,
    },
  })
end

-- editing
do
  require("mini.surround").setup()

  local ai = require("mini.ai")
  ai.setup({
    n_lines = 500,
    search_method = "cover",
    custom_textobjects = {
      u = ai.gen_spec.function_call(),
      U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }),
    },
  })

  vim.pack.add({ gh("NMAC427/guess-indent.nvim") })
  require("guess-indent").setup({})
end

-- navigation
do
  local map = vim.keymap.set

  vim.pack.add({ "https://codeberg.org/andyg/leap.nvim" })
  require("leap").opts.safe_labels = ""
  map({ "n", "x", "o" }, "f", "<Plug>(leap)", { desc = "Leap" })
  map({ "n", "x", "o" }, "F", "<Plug>(leap-from-window)", { desc = "Leap from window" })

  vim.pack.add({ gh("ibhagwan/fzf-lua") })
  local fzf = require("fzf-lua")
  fzf.setup({
    git = {
      -- lua= require("fzf-lua.config").globals.git.diff
      diff = { preview = "git diff --color=always {ref1} {ref} -- {file}" },
    },
  })
  map("n", "<leader>sr", fzf.resume, { desc = "Resume last search" })
  map("n", "<leader>sh", fzf.helptags, { desc = "Search help tags" })
  map("n", "<leader>sb", fzf.buffers, { desc = "Search buffers" })
  map("n", "<leader>sf", fzf.files, { desc = "Search files" })
  map("n", "<leader>sg", fzf.live_grep, { desc = "Search project by grep" })
  map("n", "<leader>gs", fzf.git_status, { desc = "Git status" })
  map("n", "<leader>gd", fzf.git_diff, { desc = "Git diff" })
  map("n", "<localleader>sd", fzf.lsp_document_diagnostics, { desc = "Search document diagnostics" })
  map("n", "<leader>sd", fzf.lsp_workspace_diagnostics, { desc = "Search workspace diagnostics" })

  vim.pack.add({ gh("stevearc/oil.nvim") })
  local oil = require("oil")
  oil.setup({
    view_options = {
      is_hidden_file = function(name, _)
        return name == ".DS_Store"
      end,
    },
  })
  map("n", "-", oil.open, { desc = "Open parent directory" })
end

-- Git
do
  vim.pack.add({ gh("lewis6991/gitsigns.nvim") })
  require("gitsigns").setup({
    on_attach = function(bufnr)
      local gitsigns = require("gitsigns")
      local map = vim.keymap.set

      map("n", "]h", function()
        gitsigns.nav_hunk("next")
      end, { buf = bufnr, desc = "Next hunk" })
      map("n", "[h", function()
        gitsigns.nav_hunk("prev")
      end, { buf = bufnr, desc = "Prev hunk" })
      map("n", "<localleader>hr", gitsigns.reset_hunk, { buf = bufnr, desc = "Reset hunk" })
      map("x", "<localleader>hr", function()
        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, { buf = bufnr, desc = "Reset hunk" })
      map("n", "<localleader>hd", gitsigns.diffthis, { buf = bufnr, desc = "Diff against the index" })
    end,
  })
end

-- Mason
do
  vim.pack.add({ gh("mason-org/mason.nvim") })
  require("mason").setup()

  vim.pack.add({ gh("WhoIsSethDaniel/mason-tool-installer.nvim") })
  require("mason-tool-installer").setup({
    ensure_installed = {
      "tree-sitter-cli",
      "prettier",
      "lua-language-server",
      "stylua",
      "json-lsp",
      "shellcheck",
      "texlab",
      "marksman",
      "markdownlint-cli2",
      "markdown-toc",
      "wgsl-analyzer",
    },
  })
end

-- Tree-sitter
do
  vim.pack.add({ gh("nvim-treesitter/nvim-treesitter") })

  local filetypes = { "lua", "toml", "json", "javascript", "zsh", "sh", "markdown", "rust", "wgsl" }

  local function treesitter_attach(buf, language)
    vim.treesitter.start(buf, language)
    if vim.treesitter.query.get(language, "indents") then
      vim.bo[buf].indentexpr = function()
        return require("nvim-treesitter").indentexpr()
      end
    end
  end

  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("treesitter-attach", {}),
    pattern = filetypes,
    callback = function(args)
      local buf, ft = args.buf, args.match
      local lang = assert(vim.treesitter.language.get_lang(ft))
      if vim.treesitter.language.add(lang) then
        treesitter_attach(buf, lang)
      else
        require("nvim-treesitter").install(lang):await(function(err, ok)
          if err or not ok or not vim.api.nvim_buf_is_valid(buf) then
            return
          end

          vim.api.nvim_exec_autocmds("FileType", { buf = buf, modeline = false })
        end)
      end
    end,
  })
end

-- Tree-sitter keymaps
do
  vim.pack.add({ gh("nvim-treesitter/nvim-treesitter-textobjects") })

  local ai = require("mini.ai")
  ai.config.custom_textobjects = vim.tbl_extend("force", ai.config.custom_textobjects, {
    c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
    f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
    o = ai.gen_spec.treesitter({
      a = { "@block.outer", "@conditional.outer", "@loop.outer" },
      i = { "@block.inner", "@conditional.inner", "@loop.inner" },
    }),
  })
end

-- LSP
do
  vim.pack.add({ gh("neovim/nvim-lspconfig") })

  vim.pack.add({ gh("folke/lazydev.nvim") })
  require("lazydev").setup()

  vim.lsp.config("lua_ls", {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end,
  })
  vim.lsp.enable("lua_ls")

  vim.lsp.enable("stylua")

  vim.lsp.enable("tombi")

  vim.pack.add({ gh("b0o/schemastore.nvim") })

  vim.lsp.config("jsonls", {
    before_init = function(_, config)
      config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
        json = {
          schemas = require("schemastore").json.schemas(),
        },
      })
    end,
    settings = {
      json = {
        validate = { enable = true },
      },
    },
  })
  vim.lsp.enable("jsonls")

  vim.lsp.config("texlab", {
    settings = {
      texlab = {
        chktex = { onOpenAndSave = true },
      },
    },
  })
  vim.lsp.enable("texlab")

  vim.lsp.enable("marksman")

  vim.lsp.enable("wgsl_analyzer")
end

-- LSP autocommands
do
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp-keymaps", {}),
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if not client then
        return
      end

      if client:supports_method(vim.lsp.protocol.Methods.textDocument_definition, ev.buf) then
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buf = ev.buf, desc = "Go to definition" })
      end
      if client:supports_method(vim.lsp.protocol.Methods.textDocument_declaration, ev.buf) then
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buf = ev.buf, desc = "Go to declaration" })
      end

      if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, ev.buf) then
        vim.keymap.set("n", "<localleader>th", function()
          local filter = { bufnr = ev.buf }
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
        end, { buf = ev.buf, desc = "Toggle inlay hints" })
      end
    end,
  })
end

-- LaTeX
do
  vim.pack.add({ gh("lervag/vimtex") })
  vim.g.vimtex_view_method = vim.fn.has("mac") == 1 and "galley" or "general"
end

-- Markdown
do
  vim.pack.add({ gh("MeanderingProgrammer/render-markdown.nvim") })
end

-- Rust
do
  vim.g.rustaceanvim = {
    server = {
      on_attach = function(_, bufnr)
        vim.keymap.set("n", "<localleader>em", function()
          vim.cmd.RustLsp("expandMacro")
        end, { buf = bufnr, desc = "Expand macros recursively" })
      end,
      default_settings = {
        ["rust-analyzer"] = {
          check = { command = "clippy" },
          cargo = { allFeatures = true },
          hover = {
            memoryLayout = {
              size = "decimal",
              alignment = "decimal",
              offset = "decimal",
            },
          },
          inlayHints = {
            typeHints = { hideNamedConstructor = true },
            closingBraceHints = { enable = false },
            lifetimeElisionHints = {
              enable = "skip_trivial",
              useParameterNames = true,
            },
          },
        },
      },
    },
  }
  vim.pack.add({ { src = gh("mrcjkb/rustaceanvim"), version = vim.version.range("9.*") } })

  vim.pack.add({ { src = gh("Saecki/crates.nvim"), version = "stable" } })
  vim.api.nvim_create_autocmd("BufRead", {
    group = vim.api.nvim_create_augroup("crates-setup", {}),
    pattern = "Cargo.toml",
    once = true,
    callback = function()
      require("crates").setup({
        lsp = {
          enabled = true,
          -- hover = true,
          completion = true,
          actions = true,
        },
      })
    end,
  })
end

-- WGSL
do
  vim.filetype.add({ extension = { wesl = "wgsl" } })
end

-- autocomplete
do
  vim.pack.add({ { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") } })
  require("blink.cmp").setup({
    sources = {
      default = { "lazydev", "lsp", "path", "snippets" },
      providers = {
        lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
      },
    },
    completion = {
      documentation = { auto_show = true },
    },
    signature = { enabled = true },
  })
end

-- linting
do
  vim.pack.add({ gh("mfussenegger/nvim-lint") })

  require("lint").linters_by_ft = {
    zsh = vim.fn.executable("zsh") == 1 and { "zsh" } or {},
    sh = { "shellcheck" },
    markdown = { "markdownlint-cli2" },
  }

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = vim.api.nvim_create_augroup("lint-on-save", {}),
    callback = function()
      require("lint").try_lint()
    end,
  })
end

-- formatting
do
  vim.pack.add({ gh("stevearc/conform.nvim") })
  require("conform").setup({
    formatters = {
      trim_whitespace = {
        condition = function(_, ctx)
          local ft = vim.bo[ctx.buf].filetype
          return ft ~= "markdown"
        end,
      },
      ["markdown-toc"] = {
        condition = function(_, ctx)
          for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
            if line:find("<!%-%- toc %-%->") then
              return true
            end
          end

          return false
        end,
      },
    },
    formatters_by_ft = {
      ["*"] = { "trim_newlines", "trim_whitespace" },
      markdown = { "markdown-toc", "prettier", "markdownlint-cli2" },
    },
    format_on_save = { lsp_format = "last" },
  })
end
