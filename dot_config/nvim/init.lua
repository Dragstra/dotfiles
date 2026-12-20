-- Small Neovim setup for quick edits. Needs Neovim 0.12+ (built-in vim.pack).
-- Update plugins with :lua vim.pack.update(), then `chezmoi re-add`.

vim.g.mapleader = " "

-- ---------- Options ----------
local o = vim.opt
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.scrolloff = 6
o.termguicolors = true
o.showmode = false -- already in the status line
o.winborder = "rounded"
o.splitright = true
o.splitbelow = true
o.linebreak = true -- wrap long lines at words

o.expandtab = true -- .editorconfig files override these per project
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true

o.ignorecase = true
o.smartcase = true
o.inccommand = "split" -- live preview for :s

o.clipboard = "unnamedplus" -- yank and paste use the system clipboard
o.undofile = true -- undo still works after closing the file
o.confirm = true -- ask to save instead of refusing to quit
o.updatetime = 250
o.list = true
o.listchars = { tab = "  ", trail = "·", nbsp = "␣" }

-- ---------- Plugins ----------
local gh = function(repo) return { src = "https://github.com/" .. repo } end
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      vim.schedule(function() vim.cmd("TSUpdate") end)
    end
  end,
})
vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-lualine/lualine.nvim"),
  gh("ibhagwan/fzf-lua"),
  gh("lewis6991/gitsigns.nvim"),
  gh("folke/which-key.nvim"),
  gh("nvim-treesitter/nvim-treesitter"),
}, { confirm = false })

-- Lets kitty's glass show through; floating windows stay solid.
require("catppuccin").setup({ flavour = "mocha", transparent_background = true })
vim.cmd.colorscheme("catppuccin-mocha")

require("lualine").setup({
  options = {
    section_separators = { left = "\u{e0b4}", right = "\u{e0b6}" },
    component_separators = "",
    globalstatus = true,
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = { "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})

require("gitsigns").setup()
require("which-key").setup({ preset = "helix", delay = 400 })

local fzf = require("fzf-lua")
fzf.setup({ winopts = { border = "rounded", preview = { border = "rounded" } } })
fzf.register_ui_select()

-- ---------- Syntax highlighting ----------
-- Parsers are compiled once, in the background, on first start.
if vim.fn.executable("tree-sitter") == 1 then
  require("nvim-treesitter").install({
    "bash", "c_sharp", "css", "diff", "dockerfile", "git_config", "git_rebase",
    "gitcommit", "html", "ini", "java", "javascript", "json", "php", "python",
    "sql", "ssh_config", "toml", "tsx", "typescript", "xml", "yaml",
  })
end
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
})

-- ---------- Small conveniences ----------
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank() end,
})
vim.api.nvim_create_autocmd("BufReadPost", {
  desc = "Reopen files at the last cursor position",
  callback = function(ev)
    local line = vim.api.nvim_buf_get_mark(ev.buf, '"')[1]
    local skip = vim.bo[ev.buf].filetype:match("^git")
    if not skip and line > 0 and line <= vim.api.nvim_buf_line_count(ev.buf) then
      vim.cmd('normal! g`"')
    end
  end,
})

-- ---------- Keys (press Space and wait to see them) ----------
local map = function(keys, action, desc) vim.keymap.set("n", keys, action, { desc = desc }) end
map("<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlight")
map("<leader>w", "<cmd>write<CR>", "Save")
map("<leader>q", "<cmd>quit<CR>", "Quit")
map("<leader>f", fzf.files, "Find file")
map("<leader>r", fzf.oldfiles, "Recent files")
map("<leader>/", fzf.live_grep, "Search in files")
map("<leader>b", fzf.buffers, "Open files")
map("<leader>g", fzf.git_status, "Changed files (git)")
map("<leader>d", function() require("gitsigns").preview_hunk() end, "Show git change")
map("<leader>u", function() require("gitsigns").reset_hunk() end, "Undo git change")
map("]c", function() require("gitsigns").nav_hunk("next") end, "Next git change")
map("[c", function() require("gitsigns").nav_hunk("prev") end, "Previous git change")
