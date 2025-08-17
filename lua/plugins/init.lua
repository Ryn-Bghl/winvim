return {
    {
        dir = vim.fn.stdpath("config") .. "/lua/winvim/custom/autocomplete",
        name = "autocomplete",
        config = function()
            require("winvim.custom.autocomplete").setup()
        end,
    },
--    {
--        dir = vim.fn.stdpath("config") .. "/lua/winvim/custom/autoclose",
--        name = "autoclose",
--        config = function()
--            require("winvim.custom.autoclose").setup("force")
--        end,
--    },
}

-- Add this to your ~/.config/nvim/init.lua

-- Load the homepage plugin
local homepage = require('simple-homepage')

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
