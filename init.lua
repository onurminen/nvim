----------------------------------------------------------------------
-- Leader keys (set before plugins load)
----------------------------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "

----------------------------------------------------------------------
-- Options
----------------------------------------------------------------------
local opt = vim.opt

-- UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.scrolloff = 8
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.winborder = "rounded"
opt.wrap = false
opt.showmode = false
opt.laststatus = 3

-- Editing
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true
opt.clipboard = "unnamedplus"

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

-- Behavior
opt.splitright = true
opt.splitbelow = true
opt.undofile = true
opt.swapfile = false
opt.updatetime = 250
opt.timeoutlen = 400
opt.mouse = "a"
opt.confirm = true
opt.completeopt = {"menuone", "noinsert", "popup", "fuzzy" }

-- Copying in ssh connection
if vim.env.SSH_TTY then
    local osc52 = require("vim.ui.clipboard.osc52")
    local function paste()
        return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
    end
    vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
        paste = { ["*"] = paste, ["*"] = paste },
    }
end

----------------------------------------------------------------------
-- Keymaps
----------------------------------------------------------------------
local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Move selected lines in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Keep selection when indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

-- CTRL + a to select all text
map('n', '<C-a>', 'gg0vG$')

-- CTRL + c to copy selected text
map('v', '<C-c>', 'y')

-- CTR + s and leader + w  to save file
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })

----------------------------------------------------------------------
-- Autocmds
----------------------------------------------------------------------
-- Reset cursor type to vertical bar on exit
vim.cmd([[
    autocmd VimLeave * set guicursor=a:ver25
]])

vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

-- Rebuild treesitter parsers whenever the plugin is installed or updated.
-- Must be defined BEFORE vim.pack.add().
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
    local data = ev.data
    if data.spec.name == "nvim-treesitter" and (data.kind == "install" or data.kind == "update") then
        if not data.active then vim.cmd.packadd("nvim-treesitter") end
        vim.cmd("TSUpdate")
    end
    end,
})


----------------------------------------------------------------------
-- Plugins (built-in vim.pack)
-- Installed to stdpath("data")/site/pack/core/opt, locked in
-- stdpath("config")/nvim-pack-lock.json (commit that file to pin versions).
----------------------------------------------------------------------

vim.pack.add({
    -- colors
    "https://github.com/folke/tokyonight.nvim",
    "https://github.com/mofiqul/dracula.nvim",
    "https://github.com/xiantang/darcula-dark.nvim",
    "https://github.com/mofiqul/vscode.nvim",
    { src = "https://github.com/EdenEast/nightfox.nvim", name = "nightfox" },
    { src = "https://github.com/navarasu/onedark.nvim", name = "onedark" },

    -- mini
    "https://github.com/nvim-mini/mini.nvim",

    -- LSP
    "https://github.com/neovim/nvim-lspconfig",

    -- Treesitter
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },

    -- Git signs
    "https://github.com/lewis6991/gitsigns.nvim",

    -- Markdown Preview
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",
})

----------------------------------------------------------------------
-- Plugin setup
----------------------------------------------------------------------

-- Colorscheme
vim.cmd.colorscheme("darcula-dark")

local onedark_styles = {
    "dark",
    "darker",
    "warm",
    "warmer",
    "light",
}

local current_style = 1

map("n", "<leader>ft", function()
    current_style = current_style % #onedark_styles + 1

    require("onedark").setup({
        style = onedark_styles[current_style],
    })
    require("onedark").load()

    vim.notify("OneDark: " .. onedark_styles[current_style])
end, { desc = "Cycle OneDark styles" })

-- Git signs
require("gitsigns").setup()

-- Render Markdown
require("render-markdown").setup({})
map("n", "<leader>md", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle markdown render" })

-- mini.nvim
require("mini.icons").setup()
require("mini.statusline").setup()
require("mini.pick").setup()
require("mini.extra").setup()
require("mini.files").setup()
require("mini.ai").setup()
require("mini.surround").setup()
require("mini.pairs").setup()
require("mini.completion").setup()

map("n", "<leader>ff", MiniPick.builtin.files, { desc = "Find files" })
map("n", "<leader>fg", MiniPick.builtin.grep_live, { desc = "Grep text" })
map("n", "<leader>fb", MiniPick.builtin.buffers, { desc = "Buffers" })
map("n", "<leader>fh", MiniPick.builtin.help, { desc = "Help tags" })
map("n", "<leader>fd", MiniExtra.pickers.diagnostic, { desc = "Diagnostics" })
map("n", "<leader>e", function() if not MiniFiles.close() then MiniFiles.open() end end, { desc = "File explorer" })

-- Suggestions
map("i", "<Tab>", [[pumvisible() ? "\<C-n>" : "\<Tab>"]], {expr = true })
map("i", "<S-Tab>", [[pumvisible() ? "\<C-p>" : "\<S-Tab>"]], { expr = true})
map("i", "<CR>", [[pumvisible() ? (complete_info().selected != -1 ? "\<C-y>" : "\<C-e>\<CR>") : "\<CR>"]], { expr = true })

--map("n", "<leader>fc", MiniExtra.pickers.colorschemes, { desc = "Colorschemes" })
local blocklist = {
    "default", "blue", "darkblue", "delek", "desert",
    "elflord", "evening", "habamax", "industry", "koehler",
    "lunaperche", "morning", "murphy", "pablo", "peachpuff",
    "quiet", "retrobox", "ron", "shine", "slate", "sorbet",
    "torte", "vim", "wildcharm", "zaibatsu", "zellner",
    "catppuccin-frappe", "catppuccin-nvim", "miniautumn",
    "minisummer", "minispring", "miniwinter", "randomhue",
    "miniblue", "minicyan", "minischeme", "rose-pine-dawn",
    "dawnfox", "nordfox", "terafox", "nightfox", "dracula-soft",
    "catppuccin-macchiato", "duskfox", "tokyonight-day",
    "tokyonight-moon", "unokai", "catpuccin",
    "catppuccin-latte", "catppuccin-mocha", "catppuccin",
    "rose-pine", "rose-pine-moon", "rose-pine-main",
    "tokyonight"
}

map("n", "<leader>fc", function()
    MiniExtra.pickers.colorschemes({
        names = vim.tbl_filter(function(name)
            return not vim.tbl_contains(blocklist, name)
        end, vim.fn.getcompletion("", "color")),
        preview = true,
    })
end, { desc = "Colorschemes" })

----------------------------------------------------------------------
--- Treesitter
----------------------------------------------------------------------
require("nvim-treesitter").install({ "c", "cpp", "lua", "markdown", "markdown_inline", "html", "nix", "bash"})

-- On the main branch you start treesitter yourself for each buffer.
vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        -- Starts highlighting if a parser exists for this filetype; skips otherwise
        pcall(vim.treesitter.start, ev.buf)
    end,
})

----------------------------------------------------------------------
--- No mason in nixos
----------------------------------------------------------------------
vim.lsp.enable({ "clangd", "lua_ls" })

----------------------------------------------------------------------
-- Overrides only: lspconfig already provides cmd, filetypes, root_markers
----------------------------------------------------------------------

-- C / C++
vim.lsp.config("clangd", {
  cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu" },
})

-- Lua
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = {
        checkThirdParty = false,
        library = vim.api.nvim_get_runtime_file("", true),
      },
      telemetry = { enable = false },
    },
  },
})

----------------------------------------------------------------------
-- Shared LSP behavior 
----------------------------------------------------------------------

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { border = "rounded" },
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local o = function(desc) return { buffer = ev.buf, desc = desc } end

    map("n", "gd", vim.lsp.buf.definition, o("Go to definition"))
    map("n", "gD", vim.lsp.buf.declaration, o("Go to declaration"))
    map("n", "<leader>lf", function() vim.lsp.buf.format({ async = true }) end, o("Format buffer"))
    map("n", "<leader>ld", vim.diagnostic.open_float, o("Line diagnostics"))

    if client then vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true }) end

  end,
})
