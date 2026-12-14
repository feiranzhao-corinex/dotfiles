-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here
vim.opt.list = true
vim.opt.listchars = { space = "·", tab = "» " }
vim.opt.tabstop = 8
vim.opt.expandtab = false
vim.g.snack_indent = false

-- Theme selector: follows the system dark/light setting
local function detect_theme()
  local theme

  if vim.fn.has "macunix" == 1 or vim.fn.has "mac" == 1 then
    local style = vim.fn.system { "defaults", "read", "-g", "AppleInterfaceStyle" }
    theme = vim.v.shell_error == 0 and style:match "Dark" and "dark" or "light"
  elseif vim.fn.has "win32" == 1 then
    local style = vim.fn.system {
      "reg",
      "query",
      [[HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize]],
      "/v",
      "AppsUseLightTheme",
    }

    if vim.v.shell_error == 0 then
      if style:match "0x1" then
        theme = "light"
      elseif style:match "0x0" then
        theme = "dark"
      end
    end
  elseif vim.fn.executable "gsettings" == 1 then
    local style = vim.fn.system {
      "gsettings",
      "get",
      "org.gnome.desktop.interface",
      "color-scheme",
    }

    if vim.v.shell_error == 0 then
      -- "default" means light on GNOME; gtk-theme can be stale so it is not consulted
      theme = style:match "prefer%-dark" and "dark" or "light"
    end
  end
  return theme
end

local current_theme
local function apply_theme()
  local theme = detect_theme()
  if not theme or theme == current_theme then return end
  current_theme = theme
  vim.opt.background = theme
  vim.cmd.colorscheme(theme == "light" and "kanagawa-lotus" or "kanagawa-wave")
end

apply_theme()
vim.api.nvim_create_autocmd("FocusGained", { callback = apply_theme })
_G.theme_timer = vim.uv.new_timer()
if _G.theme_timer then _G.theme_timer:start(5000, 5000, vim.schedule_wrap(apply_theme)) end

vim.opt.clipboard = "unnamedplus"
