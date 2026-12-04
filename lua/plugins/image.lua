require("image").setup({
  -- brew install jstkdng/programs/ueberzugpp
  -- -- or --
  -- brew install --cask kitty
  backend = "kitty",
  -- magick_cli shells out to the Homebrew ImageMagick; magick_rock would need the magick Lua rock built
  processor = "magick_cli",
  integrations = {
    markdown = {
      enabled = true,
      clear_in_insert_mode = true,
      download_remote_images = false,
      only_render_image_at_cursor = false,
      floating_windows = false, -- if true, images will be rendered in floating markdown windows
      filetypes = { "markdown", "vimwiki" }, -- markdown extensions (ie. quarto) can go here
    },
    neorg = {
      enabled = true,
      filetypes = { "norg" },
    },
    typst = {
      enabled = true,
      filetypes = { "typst" },
    },
    html = {
      enabled = true,
    },
    css = {
      enabled = true,
    },
  },
  max_width = nil,
  max_height = nil,
  max_width_window_percentage = nil,
  max_height_window_percentage = 50,
  window_overlap_clear_enabled = false, -- toggles images when windows are overlapped
  window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "snacks_notif", "scrollview", "scrollview_sign" },
  editor_only_render_when_focused = false, -- auto show/hide images when the editor gains/looses focus
  -- Built-in version compares against whichever tmux window was active at startup, not the one
  -- Neovim lives in, so it fails when Neovim is launched in a background window. Handled below instead.
  tmux_show_only_in_active_window = false,
  hijack_file_patterns = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.avif" }, -- render image files as images when opened
})

--- Hide images while this Neovim's tmux window isn't the one on screen.
--- Kitty-protocol images are drawn by the terminal, so tmux can't hide them when switching windows.
local tmux_pane = vim.env.TMUX_PANE
if tmux_pane then
  local image = require("image")
  local function tmux(fmt, target)
    local args = { "tmux", "display-message", "-p" }
    if target then vim.list_extend(args, { "-t", target }) end
    table.insert(args, fmt)
    return vim.trim(vim.fn.system(args))
  end
  local own_window = tmux("#{window_id}", tmux_pane)
  local hidden_by_us = false
  local group = vim.api.nvim_create_augroup("ImageTmuxWindow", { clear = true })

  local function hide_if_offscreen()
    if image.is_enabled() and tmux("#{window_id}") ~= own_window then
      image.disable()
      hidden_by_us = true
    end
  end

  -- Covers Neovim being started in a background window (no FocusLost ever fires).
  vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    callback = function()
      vim.defer_fn(hide_if_offscreen, 100)
    end,
  })

  vim.api.nvim_create_autocmd("FocusLost", {
    group = group,
    callback = function()
      -- Give tmux a moment to finish switching before asking which window is active.
      vim.defer_fn(hide_if_offscreen, 50)
    end,
  })

  vim.api.nvim_create_autocmd("FocusGained", {
    group = group,
    callback = function()
      if hidden_by_us then
        hidden_by_us = false
        image.enable()
      end
    end,
  })
end
