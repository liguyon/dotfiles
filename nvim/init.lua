------------------------------------------------------------
-- Vim general settings
------------------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.keymap.set("i", "jk", "<Esc>", { noremap = true, silent = true })

------------------------------------------------------------
-- Plugins (built-in vim.pack)
------------------------------------------------------------
vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/sainnhe/everforest",
  "https://github.com/lewis6991/gitsigns.nvim",
})

------------------------------------------------------------
-- Theme
------------------------------------------------------------
vim.o.termguicolors = true
vim.o.background = "light"
vim.g.everforest_background = "soft"
vim.cmd.colorscheme("everforest")

------------------------------------------------------------
-- Telescope
------------------------------------------------------------
require("telescope").setup({})
local builtin = require("telescope.builtin")

vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope Find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope Live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope Buffers" })
vim.keymap.set("n", "<leader>fr", builtin.oldfiles, { desc = "Telescope Recent files" })
vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "Telescope Keymaps" })
vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = "Telescope Diagnostics" })

------------------------------------------------------------
-- Gitsigns
------------------------------------------------------------
require("gitsigns").setup({
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
    end
    map("]h", function()
      gs.nav_hunk("next")
    end, "Git: next hunk")
    map("[h", function()
      gs.nav_hunk("prev")
    end, "Git: previous hunk")
    map("<leader>hp", gs.preview_hunk, "Git: preview hunk")
    map("<leader>hr", gs.reset_hunk, "Git: reset hunk")
  end,
})

------------------------------------------------------------
-- LSP
------------------------------------------------------------
-- LSP keymaps, set only when a server attaches
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    map("gd", builtin.lsp_definitions, "LSP Go to definition")
    map("gr", builtin.lsp_references, "LSP References")
    map("gi", builtin.lsp_implementations, "LSP Implementations")
    map("gy", builtin.lsp_type_definitions, "LSP Type definition")
    map("<leader>fs", builtin.lsp_document_symbols, "LSP Document symbols")
    map("<leader>fw", builtin.lsp_dynamic_workspace_symbols, "LSP Workspace symbols")
    -- Neovim defaults: K (hover), grn (rename), gra (code action),
    -- grr (references), gO (document symbols)
  end,
})

------------------------------------------------------------
-- Go
------------------------------------------------------------
vim.lsp.config("gopls", {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
})
vim.lsp.enable("gopls")

------------------------------------------------------------
-- Conform: format on save
------------------------------------------------------------
require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "goimports" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_format = "fallback",
  },
})

------------------------------------------------------------
-- tmux: run make targets in adjacent pane
------------------------------------------------------------
local tmux_target = "{last}"

local make_targets = {
  b = "build",
  r = "run",
  t = "test",
  c = "check",
}

local function tmux_make(target)
  if not vim.env.TMUX then
    vim.notify("Not inside tmux", vim.log.levels.WARN)
    return
  end
  vim.cmd("silent! write")
  vim.system({ "tmux", "send-keys", "-t", tmux_target, "make " .. target, "Enter" })
end

for key, target in pairs(make_targets) do
  vim.keymap.set("n", "<leader>m" .. key, function()
    tmux_make(target)
  end, { desc = "Tmux: make " .. target })
end
