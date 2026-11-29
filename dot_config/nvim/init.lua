-- OPTIONS 
-- Leader 
vim.g.mapleader = " "

-- Line Numbers 
vim.opt.number = true
vim.opt.relativenumber = true

-- Tab width / expand tabs 
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

-- System clipboard 
vim.opt.clipboard = "unnamedplus"

-- Smart case search 
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Persistent undo -
vim.opt.undofile = true

-- Split direction
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.splitkeep = "screen" -- keep text in same screen position when opening splits

-- Scroll offset
vim.opt.scrolloff = 999  -- Cursor stays on center line

-- Sign column
vim.opt.signcolumn = "yes"

-- True color
vim.opt.termguicolors = true

-- Faster updates
vim.opt.updatetime = 250

-- No swapfiles
vim.opt.swapfile = false

-- Sane autocomplete
vim.opt.completeopt = { "menuone", "noselect", "popup" }

-- Cursorline
vim.opt.cursorline = true

-- Don't wrap long lines
vim.opt.wrap = false

-- Show invisible characters (trailing whitespace, tabs, nbsp)
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Ask to save instead of erroring on :q with unsaved changes
vim.opt.confirm = true

-- Hide markdown syntax (e.g. *bold* renders as bold)
-- vim.opt.conceallevel = 2

-- Snappier which-key popup (default is 1000ms)
vim.opt.timeoutlen = 300

-- PLUGINS
-- Oil.nvim
vim.pack.add({ { src = "https://github.com/stevearc/oil.nvim", name = "oil" } })
require("oil").setup({
  delete_to_trash = true,
  float = {
    max_width = 60,
    max_height = 20,
  },
})
vim.keymap.set("n", "-", "<cmd>Oil float<cr>",  { desc = "Open parent directory" })

-- THEME 
vim.pack.add({ { src = "https://github.com/rose-pine/neovim", name = "rose-pine" } })
require("rose-pine").setup()
vim.cmd("colorscheme rose-pine")

-- Treesitter
vim.pack.add({ { src = "https://github.com/nvim-lua/plenary.nvim", name = "plenary" } })  -- Required for treesitter
vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter" } })
vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

-- Treesitter text objects
vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", name = "nvim-treesitter-textobjects" } })
require("nvim-treesitter-textobjects").setup({
  select = {
    lookahead = true, -- jump forward to next text object if not on one
  }
})

local select = require("nvim-treesitter-textobjects.select")
local function tobj(query)
  return function() select.select_textobject(query, "textobjects") end
end

-- Function
vim.keymap.set({ "x", "o" }, "af", tobj("@function.outer"), { desc = "around function" })
vim.keymap.set({ "x", "o" }, "if", tobj("@function.inner"), { desc = "inner function" })

-- Class
vim.keymap.set({ "x", "o" }, "ac", tobj("@class.outer"), { desc = "around class" })
vim.keymap.set({ "x", "o" }, "ic", tobj("@class.inner"), { desc = "inner class" })

-- Param / Arg
vim.keymap.set({ "x", "o" }, "aa", tobj("@parameter.outer"), { desc = "around parameter" })
vim.keymap.set({ "x", "o" }, "ia", tobj("@parameter.inner"), { desc = "inner parameter" })

-- fzf-lua
vim.pack.add({ { src = "https://github.com/ibhagwan/fzf-lua", name = "fzf-lua" } })
require("fzf-lua").setup()

vim.keymap.set("n", "<leader>ff", "<cmd>FzfLua files<cr>", { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", "<cmd>FzfLua live_grep<cr>", { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", "<cmd>FzfLua buffers<cr>", { desc = "Buffers" })

-- Gitsigns
vim.pack.add({ { src = "https://github.com/lewis6991/gitsigns.nvim", name = "gitsigns" } })
local gitsigns = require("gitsigns")
gitsigns.setup()

vim.keymap.set('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = "Toggle line blame" })
vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = "Preview hunk" })
vim.keymap.set('n', '<leader>hi', gitsigns.preview_hunk_inline, { desc = "Preview hunk inline" })
vim.keymap.set('n', '<leader>hr', gitsigns.reset_hunk, { desc = "Reset hunk" })
vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk, { desc = "Stage hunk" })
vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer, { desc = "Stage buffer" })
vim.keymap.set('n', '<leader>hR', gitsigns.reset_buffer, { desc = "Reset buffer" })
vim.keymap.set("n", "]c", function()
  if vim.wo.diff then
    vim.cmd.normal({']c', bang = true})
  else
    gitsigns.nav_hunk('next')
  end
end, { desc = "Next hunk" })
vim.keymap.set("n", "[c", function()
  if vim.wo.diff then
    vim.cmd.normal({'[c', bang = true})
  else
    gitsigns.nav_hunk('prev')
  end
end, { desc = "Previous hunk" })

-- Diffview
vim.pack.add({ { src = "https://github.com/sindrets/diffview.nvim", name = "diffview" } })
require("diffview").setup()

-- Neogit
vim.pack.add({ { src = "https://github.com/NeogitOrg/neogit", name = "neogit" } })
require("neogit").setup({
  kind = "vsplit",
  integrations = { diffview = true },
})
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Show Neogit UI" })

-- Devicons
vim.pack.add({ { src = "https://github.com/nvim-tree/nvim-web-devicons", name = "nvim-web-devicons" } })
require("nvim-web-devicons").setup()

-- Lualine
vim.pack.add({ { src = "https://github.com/nvim-lualine/lualine.nvim", name = "lualine" } })
require("lualine").setup({
  options = {
    theme = "rose-pine"
  }
})

-- Indent guides
vim.pack.add({ { src = "https://github.com/lukas-reineke/indent-blankline.nvim", name = "indent-blankline" } })
require("ibl").setup()

-- Autopairs
vim.pack.add({ { src = "https://github.com/windwp/nvim-autopairs", name = "nvim-autopairs" } })
require("nvim-autopairs").setup({
  fast_wrap = {}, -- enables fast wrap with default keybind (Alt-e)
})

-- Which-key
vim.pack.add({ { src = "https://github.com/folke/which-key.nvim", name = "which-key" } })
require("which-key").setup()

-- Nvim-surround
vim.pack.add({ { src = "https://github.com/kylechui/nvim-surround", name = "nvim-surround" } })
require("nvim-surround").setup()

-- TODO comments
vim.pack.add({ { src = "https://github.com/folke/todo-comments.nvim", name = "todo-comments" } })
local todo = require("todo-comments")
todo.setup()

vim.keymap.set("n", "]t", function() todo.jump_next() end, { desc = "Next TODO" })
vim.keymap.set("n", "[t", function() todo.jump_prev() end, { desc = "Previous TODO" })
vim.keymap.set("n", "<leader>ft", "<cmd>TodoFzfLua<cr>", { desc = "Find TODOs" })

-- Trouble — pretty diagnostics panel
vim.pack.add({ { src = "https://github.com/folke/trouble.nvim", name = "trouble" } })
require("trouble").setup()

vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
vim.keymap.set("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer Diagnostics (Trouble)" })
vim.keymap.set("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols (Trouble)" })

-- Fidget — LSP progress + notifications
vim.pack.add({ { src = "https://github.com/j-hui/fidget.nvim", name = "fidget" } })
require("fidget").setup({
  notification = {
    window = {
      align = "top",
    },
  },
})
vim.notify = require("fidget").notify

-- Alpha — dashboard
vim.pack.add({ { src = "https://github.com/goolord/alpha-nvim", name = "alpha-nvim" } })
local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")

dashboard.section.header.val = {
  [[███████╗██████╗  ██████╗  █████╗ ██████╗ ]],
  [[██╔════╝██╔══██╗██╔════╝ ██╔══██╗██╔══██╗]],
  [[█████╗  ██║  ██║██║  ███╗███████║██████╔╝]],
  [[██╔══╝  ██║  ██║██║   ██║██╔══██║██╔══██╗]],
  [[███████╗██████╔╝╚██████╔╝██║  ██║██║  ██║]],
  [[╚══════╝╚═════╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝]],
  [[    ██╗   ██╗ █████╗ ██████╗ ███████╗██╗      █████╗     ]],
  [[    ██║   ██║██╔══██╗██╔══██╗██╔════╝██║     ██╔══██╗    ]],
  [[    ██║   ██║███████║██████╔╝█████╗  ██║     ███████║    ]],
  [[    ╚██╗ ██╔╝██╔══██║██╔══██╗██╔══╝  ██║     ██╔══██║    ]],
  [[     ╚████╔╝ ██║  ██║██║  ██║███████╗███████╗██║  ██║    ]],
  [[      ╚═══╝  ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝╚═╝  ╚═╝    ]],
}

dashboard.section.buttons.val = {
  dashboard.button("f", "  Find file",    "<cmd>FzfLua files<cr>"),
  dashboard.button("r", "  Recent files", "<cmd>FzfLua oldfiles<cr>"),
  dashboard.button("g", "  Live grep",    "<cmd>FzfLua live_grep<cr>"),
  dashboard.button("n", "  New file",     "<cmd>ene<cr>"),
  dashboard.button("c", "  Config",       "<cmd>e $MYVIMRC<cr>"),
  dashboard.button("q", "  Quit",         "<cmd>qa<cr>"),
}

alpha.setup(dashboard.config)

-- Smear cursor animation
-- vim.pack.add({ { src = "https://github.com/sphamba/smear-cursor.nvim", name = "smear-cursor" } })
-- require("smear_cursor").setup({
--   smear_between_buffers = true,
--   smear_between_neighbor_lines = true,
--   legacy_computing_symbols_support = true,
--   stiffness = 0.59,
--   trailing_stiffness = 0.28,
-- })

-- Neoscroll — smooth scrolling
vim.pack.add({ { src = "https://github.com/karb94/neoscroll.nvim", name = "neoscroll" } })
require("neoscroll").setup()

-- TERMINAL
-- Escape exits terminal mode (way better than <C-\><C-n>)
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Quick terminal in vertical split
vim.keymap.set("n", "<leader>ot", "<cmd>vsplit | terminal<cr>", { desc = "Open terminal" })

-- Auto-clean terminal buffers (no numbers, enter insert mode)
vim.api.nvim_create_autocmd("TermOpen", {
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
    vim.cmd("startinsert")
  end,
})

vim.keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Move to left split" })
vim.keymap.set("t", "<C-j>", "<C-\\><C-n><C-w>j", { desc = "Move to below split" })
vim.keymap.set("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Move to above split" })
vim.keymap.set("t", "<C-l>", "<C-\\><C-n><C-w>l", { desc = "Move to right split" })

-- Markview
vim.pack.add({ { src = "https://github.com/OXY2DEV/markview.nvim", name = "markview" } })
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- Blink.cmp — completion
vim.pack.add({ { src = "https://github.com/saghen/blink.cmp", name = "blink.cmp" } })
require("blink.cmp").setup({
  keymap = {
    preset = "default",
    ["<CR>"] = { "accept", "fallback" },
  },
  appearance = { nerd_font_variant = "mono" },
  sources = { default = { "lsp", "path", "snippets", "buffer" } },
  completion = {
    documentation = { auto_show = true },
  },
})

-- LSP server configs
local capabilities = require("blink.cmp").get_lsp_capabilities()

vim.lsp.config["ts_ls"] = {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
  root_markers = { "tsconfig.json", "package.json", ".git" },
  capabilities = capabilities,
  init_options = {
    preferences = {
      includePackageJsonAutoImports = "on",
      includeCompletionsForModuleExports = true,
      includeCompletionsForImportStatements = true,
    },
  },
  settings = {
    typescript = {
      preferences = {
        includePackageJsonAutoImports = "on",
        includeCompletionsForModuleExports = true,
      },
      suggest = {
        autoImports = true,
        completeFunctionCalls = true,
      },
    },
    javascript = {
      preferences = {
        includePackageJsonAutoImports = "on",
        includeCompletionsForModuleExports = true,
      },
      suggest = {
        autoImports = true,
      },
    },
  },
}

vim.lsp.config["gopls"] = {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork" },
  root_markers = { "go.mod", ".git" },
  capabilities = capabilities,
}

vim.lsp.config["rust_analyzer"] = {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", ".git" },
  capabilities = capabilities,
}

vim.lsp.config["lua_ls"] = {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", "init.lua", ".git" },
  capabilities = capabilities,
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
      },
      workspace = {
        library = { vim.env.VIMRUNTIME }
      },
      diagnostics = {
        globals = { "vim" },
      },
    },
  },
}

vim.lsp.config["html"] = {
  cmd = { "vscode-html-language-server", "--stdio" },
  filetypes = { "html" },
  root_markers = { ".git" },
  capabilities = capabilities,
}

vim.lsp.config["cssls"] = {
  cmd = { "vscode-css-language-server", "--stdio" },
  filetypes = { "css", "scss", "less" },
  root_markers = { ".git" },
  capabilities = capabilities,
}

vim.lsp.config["jsonls"] = {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
  root_markers = { ".git" },
  capabilities = capabilities,
}

vim.lsp.config["markdown_oxide"] = {
  cmd = { "markdown-oxide" },
  filetypes = { "markdown" },
  root_markers = { ".obsidian", ".moxide.toml", ".git" },
  capabilities = capabilities,
}

vim.lsp.config["zls"] = {
  cmd = { "zls" },
  filetypes = { "zig", "zon" },
  root_markers = { "build.zig", "build.zig.zon", ".git" },
  capabilities = capabilities,
  settings = {
    zls = {
      enable_build_on_save = true,
    },
  },
}

-- Angular Language Service
-- Expects @angular/language-server installed locally per project:
--   npm install --save-dev @angular/language-server
-- The cmd is a function so paths resolve dynamically from each project's root.
vim.lsp.config["angularls"] = {
  cmd = function(dispatchers, config)
    local root = config.root_dir or vim.fn.getcwd()
    return vim.lsp.rpc.start({
      root .. "/node_modules/.bin/ngserver",
      "--stdio",
      "--tsProbeLocations", root .. "/node_modules",
      "--ngProbeLocations", root .. "/node_modules",
    }, dispatchers)
  end,
  filetypes = { "typescript", "html" },
  root_markers = { "angular.json", "nx.json" },
  capabilities = capabilities,
}

-- Enable all LSP's
vim.lsp.enable({ "ts_ls", "gopls", "rust_analyzer", "lua_ls", "html", "cssls", "jsonls", "markdown_oxide", "angularls", "zls" })

-- When LSP attaches, set up keymaps and completion
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local buf = args.buf

    -- Keymaps (only active in buffers with LSP)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Goto definition")
    map("gr", vim.lsp.buf.references, "Goto references")
    map("K", vim.lsp.buf.hover, "Hover docs")
    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>cf", vim.lsp.buf.format, "Format Buffer")
    map("[d", function() vim.diagnostic.jump({ count = -1 }) end, "Previous diagnostic")
    map("]d", function() vim.diagnostic.jump({ count = 1 }) end, "Next diagnostic")
    
    -- Format on save (opt-in per filetype)
    local fmt_ft = { zig = true, zon = true }
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if fmt_ft[vim.bo[buf].filetype]
      and client
      and client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = buf, id = client.id })
        end,
      })
    end
  end,
})

-- ZIG
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "zig", "zon" },
  callback = function(args)
    local buf = args.buf

    vim.bo[buf].errorformat = table.concat({
      "%f:%l:%c: %trror: %m",
      "%f:%l:%c: %tarning: %m",
      "%f:%l:%c: %tote: %m",
      "%f:%l:%c: 0x%*[0-9a-fA-F] in %m",  -- stack trace frames
      "%-G%.%#",                          -- ignore everything else
    }, ",")

    -- compile-ish -> quickfix
    local function qf(cmd)
      vim.cmd("silent! wall")
      vim.bo[buf].makeprg = cmd
      vim.cmd("silent make")
      vim.cmd("redraw!")
      if #vim.fn.getqflist() > 0 then
        vim.cmd("copen")
      else
        vim.notify(cmd .. "  ✓")
      end
    end

    -- tests -> raw output in a split
    local function run(cmd)
      vim.cmd("silent! wall")
      vim.cmd("botright 15split")
      vim.cmd("terminal " .. cmd)
      vim.cmd("stopinsert")
    end

    local function file()
      return vim.fn.shellescape(vim.fn.expand("%:p"))
    end

    local function map(lhs, fn, desc)
      vim.keymap.set("n", lhs, fn, { buffer = buf, desc = desc })
    end

    map("<leader>zt", function() run("zig test " .. file()) end, "zig test (file)")
    map("<leader>zT", function() run("zig build test --summary all") end, "zig build test")
    map("<leader>zb", function() qf("zig build") end, "zig build")
    map("<leader>zr", function() run("zig build run") end, "zig build run")
  end,
})

-- KEYMAPS
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left split" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to below split" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to above split" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right split" })
vim.keymap.set("n", "<leader>v", "<cmd>vsplit<cr>", { desc = "Vertical split" })                                                                                                       
vim.keymap.set("n", "<leader>s", "<cmd>split<cr>", { desc = "Horizontal split" })
vim.keymap.set("n", "<leader>q", "<cmd>bd<cr>", { desc = "Close buffer" })
