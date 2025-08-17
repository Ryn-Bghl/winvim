-- lua/winvim/core/options.lua
-- vim.g.mapleader = " "
-- vim.g.maplocalleader = ","
--
-- vim.opt.number = true
-- vim.opt.relativenumber = true
--

-- ~/.config/nvim/init.lua
-- Complete Neovim configuration in one file

-- ============================================================================
-- BASIC SETTINGS
-- ============================================================================

-- Set leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.showmode = false
vim.opt.clipboard = "unnamedplus"
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.inccommand = "split"
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.hlsearch = true

-- Indentation
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.autoindent = true
vim.opt.smartindent = true

-- Colors
vim.opt.termguicolors = true

-- ============================================================================
-- AUTO COMMANDS
-- ============================================================================

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    callback = function()
        vim.highlight.on_yank()
    end,
})

-- Remove trailing whitespace on save
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*",
    callback = function()
        local save_cursor = vim.fn.getpos(".")
        vim.cmd([[%s/\s\+$//e]])
        vim.fn.setpos(".", save_cursor)
    end,
})

-- Auto-format on save for web files
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = { "*.js", "*.jsx", "*.ts", "*.tsx", "*.json", "*.css", "*.scss", "*.html", "*.vue" },
    callback = function()
        vim.lsp.buf.format({ async = false })
    end,
})

-- ============================================================================
-- KEY MAPPINGS
-- ============================================================================

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Exit terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Window navigation
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- Move lines up/down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Better indenting
vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")

-- File operations
vim.keymap.set("n", "<leader>w", "<cmd>w<CR>", { desc = "Save file" })
vim.keymap.set("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit" })
vim.keymap.set("n", "<leader>x", "<cmd>x<CR>", { desc = "Save and quit" })

-- ============================================================================
-- AUTO-CLOSING BRACKETS AND QUOTES
-- ============================================================================

local function setup_autopairs()
    local autopairs = {
        ["("] = ")",
        ["["] = "]",
        ["{"] = "}",
        ['"'] = '"',
        ["'"] = "'",
        ["`"] = "`",
    }

    for open, close in pairs(autopairs) do
        -- Auto-close
        vim.keymap.set("i", open, function()
            local col = vim.fn.col(".")
            local line = vim.fn.getline(".")
            local next_char = line:sub(col, col)

            if open == close then -- Handle quotes
                if next_char == close then
                    return "<Right>"
                else
                    return open .. close .. "<Left>"
                end
            else -- Handle brackets
                return open .. close .. "<Left>"
            end
        end, { expr = true })

        -- Skip closing bracket if it's already there
        if open ~= close then
            vim.keymap.set("i", close, function()
                local col = vim.fn.col(".")
                local line = vim.fn.getline(".")
                local next_char = line:sub(col, col)

                if next_char == close then
                    return "<Right>"
                else
                    return close
                end
            end, { expr = true })
        end
    end

    -- Handle Enter key for brackets
    vim.keymap.set("i", "<CR>", function()
        local col = vim.fn.col(".")
        local line = vim.fn.getline(".")
        local prev_char = line:sub(col - 1, col - 1)
        local next_char = line:sub(col, col)

        local pairs = {
            ["{"] = "}",
            ["["] = "]",
            ["("] = ")",
        }

        if pairs[prev_char] == next_char then
            return "<CR><Esc>O"
        else
            return "<CR>"
        end
    end, { expr = true })

    -- Handle Backspace
    vim.keymap.set("i", "<BS>", function()
        local col = vim.fn.col(".")
        local line = vim.fn.getline(".")
        local prev_char = line:sub(col - 1, col - 1)
        local next_char = line:sub(col, col)

        local pairs = {
            ["("] = ")",
            ["["] = "]",
            ["{"] = "}",
            ['"'] = '"',
            ["'"] = "'",
            ["`"] = "`",
        }

        if pairs[prev_char] == next_char then
            return "<BS><Del>"
        else
            return "<BS>"
        end
    end, { expr = true })
end

setup_autopairs()

-- ============================================================================
-- SIMPLE FILE EXPLORER
-- ============================================================================

vim.keymap.set("n", "<leader>e", vim.cmd.Ex, { desc = "Open file explorer" })

-- Netrw settings
vim.g.netrw_browse_split = 0
vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25

-- ============================================================================
-- SEARCH AND REPLACE HELPERS
-- ============================================================================

-- Quick find and replace
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
{ desc = "Replace word under cursor" })

-- Search in files (using built-in grep)
vim.keymap.set("n", "<leader>f", function()
    local word = vim.fn.input("Search for: ")
    if word ~= "" then
        vim.cmd("vimgrep /" .. word .. "/j **/*")
        vim.cmd("copen")
    end
end, { desc = "Search in files" })

-- ============================================================================
-- SIMPLE SYNTAX HIGHLIGHTING AND INDENTATION
-- ============================================================================

-- Enable syntax highlighting
vim.cmd("syntax enable")

-- File type detection
vim.cmd("filetype plugin indent on")

-- Improved syntax highlighting for web files
vim.api.nvim_create_autocmd({"BufNewFile", "BufRead"}, {
    pattern = {"*.js", "*.jsx", "*.mjs", "*.ts", "*.tsx"},
    callback = function()
        vim.bo.filetype = "javascript"
    end,
})

vim.api.nvim_create_autocmd({"BufNewFile", "BufRead"}, {
    pattern = {"*.vue"},
    callback = function()
        vim.bo.filetype = "vue"
    end,
})

-- ============================================================================
-- SIMPLE COMPLETION
-- ============================================================================

-- Enable basic completion
vim.opt.completeopt = { "menu", "menuone", "noselect" }

-- Simple word completion
vim.keymap.set("i", "<C-n>", "<C-x><C-n>", { desc = "Word completion" })
vim.keymap.set("i", "<C-f>", "<C-x><C-f>", { desc = "File completion" })
vim.keymap.set("i", "<C-l>", "<C-x><C-l>", { desc = "Line completion" })

-- ============================================================================
-- SIMPLE COMMENTING
-- ============================================================================

local function toggle_comment()
    local line = vim.fn.getline(".")
    local filetype = vim.bo.filetype

    local comment_chars = {
        javascript = "//",
        typescript = "//",
        css = "/*",
        scss = "//",
        html = "<!--",
        vue = "//",
        lua = "--",
        python = "#",
        bash = "#",
        sh = "#",
    }

    local comment = comment_chars[filetype] or "//"

    if line:match("^%s*" .. vim.pesc(comment)) then
        -- Uncomment
        local new_line = line:gsub("^(%s*)" .. vim.pesc(comment) .. "%s?", "%1")
        vim.fn.setline(".", new_line)
    else
        -- Comment
        local indent = line:match("^%s*")
        local new_line = indent .. comment .. " " .. line:sub(#indent + 1)
        vim.fn.setline(".", new_line)
    end
end

vim.keymap.set("n", "<leader>t", toggle_comment, { desc = "Toggle comment" })

-- Visual mode commenting
vim.keymap.set("v", "<leader>/", function()
    local start_line = vim.fn.line("'<")
    local end_line = vim.fn.line("'>")

    for i = start_line, end_line do
        vim.fn.cursor(i, 1)
        toggle_comment()
    end
end, { desc = "Toggle comment (visual)" })

-- ============================================================================
-- SIMPLE STATUSLINE
-- ============================================================================

local function simple_statusline()
    local mode_map = {
        n = "NORMAL",
        i = "INSERT",
        v = "VISUAL",
        V = "V-LINE",
        c = "COMMAND",
        r = "REPLACE",
        t = "TERMINAL",
    }

    local mode = mode_map[vim.fn.mode()] or "UNKNOWN"
    local file = vim.fn.expand("%:t")
    local modified = vim.bo.modified and " ●" or ""
    local readonly = vim.bo.readonly and " 🔒" or ""
    local line = vim.fn.line(".")
    local col = vim.fn.col(".")
    local total_lines = vim.fn.line("$")
    local filetype = vim.bo.filetype ~= "" and " " .. vim.bo.filetype or ""

    return string.format(
        " %s │ %s%s%s │ %d:%d/%d%s ",
        mode, file, modified, readonly, line, col, total_lines, filetype
    )
end

vim.opt.statusline = "%!v:lua.simple_statusline()"
_G.simple_statusline = simple_statusline

-- Set default theme
vim.cmd("colorscheme wildcharm")

-- ============================================================================
-- WEB DEVELOPMENT HELPERS
-- ============================================================================

-- Quick HTML structure
vim.keymap.set("n", "<leader>h", function()
    local lines = {
        "<!DOCTYPE html>",
        "<html lang=\"en\">",
        "<head>",
        "  <meta charset=\"UTF-8\">",
        "  <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">",
        "  <title>Document</title>",
        "</head>",
        "<body>",
        "  ",
        "</body>",
        "</html>"
    }
    vim.api.nvim_put(lines, "l", true, true)
    vim.fn.cursor(9, 3) -- Position cursor in body
end, { desc = "Insert HTML boilerplate" })

-- CSS quick snippets
vim.keymap.set("n", "<leader>c", function()
    local snippet = vim.fn.input("CSS snippet (flex/grid/center): ")
    local snippets = {
        flex = {"display: flex;", "justify-content: center;", "align-items: center;"},
        grid = {"display: grid;", "place-items: center;"},
        center = {"margin: 0 auto;", "text-align: center;"}
    }

    if snippets[snippet] then
        vim.api.nvim_put(snippets[snippet], "l", true, true)
    end
end, { desc = "Insert CSS snippet" })

-- JavaScript console.log shortcut
vim.keymap.set("n", "<leader>l", function()
    local word = vim.fn.expand("<cword>")
    local line = "console.log('" .. word .. ":', " .. word .. ");"
    vim.api.nvim_put({line}, "l", true, true)
end, { desc = "Insert console.log" })

-- ============================================================================
-- FINAL SETTINGS
-- ============================================================================

-- Disable mouse in insert mode for better typing experience
vim.api.nvim_create_autocmd("InsertEnter", {
    callback = function()
        vim.opt.mouse = ""
    end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
    callback = function()
        vim.opt.mouse = "a"
    end,
})

-- Welcome message
vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        if vim.fn.argc() == 0 then
            print("🚀 Neovim ready for web development!")
            print("Leader key: <Space>")
            print("Key mappings: <leader>h (HTML), <leader>c (CSS), <leader>l (console.log)")
            print("File explorer: <leader>e | Comment toggle: <leader>t")
        end
    end,
})

print("✅ Neovim configuration loaded successfully!")

