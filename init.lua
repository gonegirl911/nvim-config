-- options
do
  vim.loader.enable()

  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.signcolumn = "yes"

  vim.o.wrap = false

  vim.o.expandtab = true
  vim.o.shiftwidth = 4
  vim.o.tabstop = 4

  vim.filetype.add({
    pattern = {
      [".*/%.config/opencode/cli%.json"] = "jsonc",
    },
  })

  -- he:

  vim.o.undofile = true

  vim.o.confirm = true
end

local function gh(repo)
  return "https://github.com/" .. repo
end

-- UX / UI plugins
do
  vim.pack.add({ gh("NMAC427/guess-indent.nvim") })
  require("guess-indent").setup({})

  vim.pack.add({ gh("echasnovski/mini.nvim") })
  require("mini.trailspace").setup()

  vim.pack.add({ gh("HiPhish/rainbow-delimiters.nvim") })

  vim.pack.add({ gh("ellisonleao/gruvbox.nvim") })
  require("gruvbox").setup({
    italic = {
      strings = false,
      emphasis = true,
      comments = false,
      operators = false,
      folds = false,
    },
    contrast = "hard",
  })
  vim.cmd.colorscheme("gruvbox")
end

-- LSP
do
  vim.pack.add({ gh("j-hui/fidget.nvim") })
  require("fidget").setup({})

  vim.pack.add({ gh("mason-org/mason.nvim") })
  require("mason").setup()

  vim.pack.add({ gh("WhoIsSethDaniel/mason-tool-installer.nvim") })
  require("mason-tool-installer").setup({
    ensure_installed = { "tree-sitter-cli", "lua-language-server", "stylua", "taplo", "json-lsp" },
  })

  vim.pack.add({ gh("neovim/nvim-lspconfig") })

  vim.pack.add({ gh("folke/lazydev.nvim") })
  require("lazydev").setup()

  vim.pack.add({ gh("b0o/schemastore.nvim") })

  vim.lsp.config("lua_ls", {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end,
    settings = {
      Lua = {
        hint = { enable = false },
      },
    },
  })
  vim.lsp.enable("lua_ls")

  vim.lsp.enable("stylua")

  vim.lsp.config("taplo", {
    root_dir = function(bufnr, on_dir)
      on_dir(
        vim.fs.root(bufnr, { ".taplo.toml", "taplo.toml", ".git" }) or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
      )
    end,
  })
  vim.lsp.enable("taplo")

  vim.lsp.config("jsonls", {
    settings = {
      json = {
        schemas = require("schemastore").json.schemas(),
        validate = { enable = true },
      },
    },
  })
  vim.lsp.enable("jsonls")
end

-- autocomplete
do
  vim.pack.add({ { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") } })
  require("blink.cmp").setup({
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 500 },
    },
    sources = {
      default = { "lazydev", "lsp", "path", "snippets", "buffer" },
      providers = {
        lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
      },
    },
  })
end

-- Tree-sitter
do
  vim.pack.add({ { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" } })

  local filetypes = { "lua", "toml", "json", "jsonc" }

  local missing_parsers = {}
  for _, ft in ipairs(filetypes) do
    local lang = vim.treesitter.language.get_lang(ft)
    assert(lang, "Tree-sitter: unknown filetype in `filetypes`: " .. ft)
    if not vim.treesitter.language.add(lang) then
      table.insert(missing_parsers, lang)
    end
  end

  require("nvim-treesitter").install(missing_parsers)

  vim.api.nvim_create_autocmd("FileType", {
    pattern = filetypes,
    callback = function(args)
      pcall(vim.treesitter.start, args.buf)
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
  })
end

-- formatting
do
  vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("trim-on-save", { clear = true }),
    callback = function()
      local trailspace = require("mini.trailspace")
      trailspace.trim()
      trailspace.trim_last_lines()
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("format-on-save", { clear = true }),
    callback = function(ev)
      vim.lsp.buf.format({ bufnr = ev.buf })
    end,
  })
end
