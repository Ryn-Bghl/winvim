-- Windows: ~/AppData/Local/nvim/lua/simple-homepage.lua
-- Or: C:\Users\YourUsername\AppData\Local\nvim\lua\simple-homepage.lua
local M = {}

-- Configuration
local config = {
  header = {
    "                                          ",
    "    ██╗    ██╗██╗███╗   ██╗██╗   ██╗██╗███╗   ███╗    ",
    "    ██║    ██║██║████╗  ██║██║   ██║██║████╗ ████║    ",
    "    ██║ █╗ ██║██║██╔██╗ ██║██║   ██║██║██╔████╔██║    ",
    "    ██║███╗██║██║██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║    ",
    "    ╚███╔███╔╝██║██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║    ",
    "     ╚══╝╚══╝ ╚═╝╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝    ",
    "                                                      ",
    "               ⚡ Your Windows Neovim ⚡              ",
    "                                                      ",
  },
  menu_items = {
    { key = "n", desc = "📄 New file", action = "enew" },
    { key = "e", desc = "🗃️ File Explorer", action = "Ex" },
    { key = "c", desc = "⚙️ Configuration", action = "edit " .. vim.fn.stdpath('config') .. "/init.lua" },
    { key = "q", desc = "❌ Quit", action = "qa" },
  }
}

-- Create the homepage buffer
function M.create_homepage()
  -- Create new buffer
  local buf = vim.api.nvim_create_buf(false, true)

  -- Set buffer options
  vim.api.nvim_buf_set_option(buf, 'buftype', 'nofile')
  vim.api.nvim_buf_set_option(buf, 'bufhidden', 'wipe')
  vim.api.nvim_buf_set_option(buf, 'swapfile', false)
  vim.api.nvim_buf_set_option(buf, 'modifiable', false)

  -- Switch to the buffer
  vim.api.nvim_set_current_buf(buf)

  -- Set window options to hide UI elements
  vim.api.nvim_win_set_option(0, 'number', false)
  vim.api.nvim_win_set_option(0, 'relativenumber', false)
  vim.api.nvim_win_set_option(0, 'signcolumn', 'no')
  vim.api.nvim_win_set_option(0, 'foldcolumn', '0')
  vim.api.nvim_win_set_option(0, 'colorcolumn', '')
  vim.api.nvim_win_set_option(0, 'cursorline', false)
  vim.api.nvim_win_set_option(0, 'cursorcolumn', false)

  -- Hide fillchars (dots, tildes, etc.)
  vim.api.nvim_win_set_option(0, 'fillchars', 'eob: ')

  -- Hide list characters (spaces, tabs, etc.)
  vim.api.nvim_win_set_option(0, 'list', false)

  -- Build content
  local lines = {}

  -- Add header
  for _, line in ipairs(config.header) do
    table.insert(lines, line)
  end

  -- Add spacing
  table.insert(lines, "")
  table.insert(lines, "")

  -- Add menu items
  for _, item in ipairs(config.menu_items) do
    local line = string.format("  [%s] %s", item.key, item.desc)
    table.insert(lines, line)
  end

  -- Add footer
  table.insert(lines, "")
  table.insert(lines, "  Press key to select • ESC to dismiss")

  -- Set buffer content
  vim.api.nvim_buf_set_option(buf, 'modifiable', true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_set_option(buf, 'modifiable', false)

  -- Center the content
  M.center_content(buf)

  -- Set up keymaps
  M.setup_keymaps(buf)

  -- Set up highlights
  M.setup_highlights(buf)
end

-- Center the content in the window
function M.center_content(buf)
  local win_height = vim.api.nvim_win_get_height(0)
  local win_width = vim.api.nvim_win_get_width(0)

  -- Get all lines
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local content_height = #lines

  -- Calculate vertical padding
  local pad_top = math.max(0, math.floor((win_height - content_height) / 2))

  -- Find the maximum line width for horizontal centering
  local max_width = 0
  for _, line in ipairs(lines) do
    max_width = math.max(max_width, vim.fn.strdisplaywidth(line))
  end

  -- Calculate horizontal padding
  local pad_left = math.max(0, math.floor((win_width - max_width) / 2))
  local padding_str = string.rep(" ", pad_left)

  -- Center each line horizontally
  local centered_lines = {}
  for _, line in ipairs(lines) do
    if line == "" then
      table.insert(centered_lines, "")
    else
      table.insert(centered_lines, padding_str .. line)
    end
  end

  -- Add vertical padding at the top
  local padding_lines = {}
  for _ = 1, pad_top do
    table.insert(padding_lines, "")
  end

  -- Combine vertical padding with centered content
  local final_lines = {}
  for _, line in ipairs(padding_lines) do
    table.insert(final_lines, line)
  end
  for _, line in ipairs(centered_lines) do
    table.insert(final_lines, line)
  end

  -- Update buffer content
  vim.api.nvim_buf_set_option(buf, 'modifiable', true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, final_lines)
  vim.api.nvim_buf_set_option(buf, 'modifiable', false)
end

-- Setup key mappings
function M.setup_keymaps(buf)
  local opts = { buffer = buf, silent = true }

  -- Menu item shortcuts
  for _, item in ipairs(config.menu_items) do
    vim.keymap.set('n', item.key, function()
      vim.cmd(item.action)
    end, opts)
  end

  -- ESC to close
  vim.keymap.set('n', '<Esc>', function()
    vim.cmd('bd')
  end, opts)

  -- Disable other keys
  local disabled_keys = {'i', 'I', 'a','A', 'o', 'O', 'x', 'd', 'D','s', 'S'}
  for _, key in ipairs(disabled_keys) do
    vim.keymap.set('n', key, '<Nop>', opts)
  end
end

-- Setup syntax highlighting
function M.setup_highlights(buf)
  -- Create highlight groups
  vim.api.nvim_set_hl(0, 'ASCII', { fg = '#7df9ff', bold = true })
  vim.api.nvim_set_hl(0, 'HomepageHeader', { fg = '#7aa2f7', bold = true })
  vim.api.nvim_set_hl(0, 'HomepageKey', { fg = '#f7768e', bold = true })
  vim.api.nvim_set_hl(0, 'HomepageDesc', { fg = '#9ece6a' })
  vim.api.nvim_set_hl(0, 'HomepageFooter', { fg = '#565f89', italic = true })

  -- Apply highlights
  local ns_id = vim.api.nvim_create_namespace('homepage')
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

  for i, line in ipairs(lines) do
    local line_num = i - 1

    -- Highlight ASCII ART
    if line:match(".*") then
        vim.api.nvim_buf_add_highlight(buf, ns_id, 'ASCII', line_num, 0, -1)
    end

    -- Highlight header
    if line:match("⚡.*⚡") then
      vim.api.nvim_buf_add_highlight(buf, ns_id, 'HomepageHeader', line_num, 0, -1)
    end

    -- Highlight menu items
    local key_match = line:match("%[(.-)%]")
    if key_match then
      local start_pos = line:find("%[")
      local end_pos = line:find("%]")
      vim.api.nvim_buf_add_highlight(buf, ns_id, 'HomepageKey', line_num, start_pos - 1, end_pos)
      vim.api.nvim_buf_add_highlight(buf, ns_id, 'HomepageDesc', line_num, end_pos, -1)
    end

    -- Highlight footer
    if line:match("Press key") then
      vim.api.nvim_buf_add_highlight(buf, ns_id, 'HomepageFooter', line_num, 0, -1)
    end
  end
end

-- Auto command to show homepage on empty Neovim start
function M.setup_autocmd()
  vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
      -- Only show if no files were opened
      if vim.fn.argc() == 0 and vim.api.nvim_buf_get_name(0) == "" then
        M.create_homepage()
      end
    end,
  })
end

-- User command to manually open homepage
function M.setup_commands()
  vim.api.nvim_create_user_command('Homepage', function()
    M.create_homepage()
  end, {})
end

-- Initialize the plugin
function M.setup()
  M.setup_autocmd()
  M.setup_commands()
end

return M
