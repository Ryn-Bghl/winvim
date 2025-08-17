-- init.lua
require("config.winvim")       -- Charge toutes les configs de base
-- require("lazy").setup("winvim.plugins")  -- Charge les plugins via lazy.nvim

-- Add this to your ~/.config/nvim/init.lua

-- Load the homepage plugin
local homepage = require('home-page')

-- Initialize the plugin
homepage.setup()

-- Optional: Create a keymap to open homepage anytime
vim.keymap.set('n', '<leader>h', function()
    homepage.create_homepage()
end, { desc = 'Open Homepage' })

-- Optional: Customize the config if you want
-- You can modify the simple-homepage.lua file directly, or override here:
--[[
local custom_homepage = require('simple-homepage')
custom_homepage.config = {
    header = {
        "    🚀 My Custom Neovim    ",
        "                          ",
    },
    menu_items = {
        { key = "e", desc = "📝 Edit file", action = "edit" },
        { key = "f", desc = "🔍 Find files", action = "Telescope find_files" },
        -- Add more custom items...
    }
}
--]]
