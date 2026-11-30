--- NEXUS v2 — compact daily driver.
--- The previous config is archived in wezterm.classic.lua.
---
--- Keyboard note: the kitty keyboard protocol is deliberately OFF here. On
--- several layouts (Nordic, German, ...) it eats shifted/AltGr characters
--- such as `/` and `§`. No plain key is bound in this config, so typing is
--- left completely alone. Discover bindings with leader (ALT+e) then ?.

local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

--------------------------------------------------------------------------------
-- User options — edit these, not the code below
--------------------------------------------------------------------------------
local shell = 'fish'
local font = 'JetBrainsMono Nerd Font Mono'
local font_size = 13.0
local theme = 'auto' -- 'auto' | 'aura' | 'daylight'
local day_theme = 'daylight'
local night_theme = 'aura'
local latitude, longitude = nil, nil -- optional: real sunrise/sunset instead of OS appearance

--------------------------------------------------------------------------------
-- Themes — the 16 terminal colors live in colors/*.toml; the chrome is derived
--------------------------------------------------------------------------------
local themes = {
  aura = {
    name = 'Aura Glass', mode = 'dark', file = 'aura.toml',
    accent = '#67E8F9', tint = '#C9A7FF', muted = '#7487A8',
    bar = '#080D1A', surface = '#121B33', line = '#243250',
    gradient = { '#0B1020', '#101B36', '#0A1226' }, opacity = 0.94,
  },
  daylight = {
    name = 'Daylight Porcelain', mode = 'light', file = 'daylight.toml',
    accent = '#2F5BEA', tint = '#B4740B', muted = '#71809A',
    bar = '#E8EDF7', surface = '#FFFFFF', line = '#CFD8E8',
    gradient = { '#F4F6FB', '#E9EEF9', '#F7F9FD' }, opacity = 0.97,
  },
}

local dir = wezterm.config_dir or '.'
local glyph = {
  table = wezterm.nerdfonts.oct_table,
  folder = wezterm.nerdfonts.md_folder,
  clock = wezterm.nerdfonts.md_clock,
  palette = wezterm.nerdfonts.md_palette,
  eye = wezterm.nerdfonts.md_eye,
}

local function load_theme(key)
  local t = themes[key]
  local path = dir .. '/colors/' .. t.file
  if wezterm.add_to_config_reload_watch_list then
    wezterm.add_to_config_reload_watch_list(path)
  end
  local ok, colors = pcall(wezterm.color.load_scheme, path)
  if not ok or type(colors) ~= 'table' then
    colors = wezterm.color.get_default_colors()
  end
  colors.tab_bar = {
    background = t.bar,
    active_tab = { bg_color = t.surface, fg_color = t.accent, intensity = 'Bold' },
    inactive_tab = { bg_color = t.bar, fg_color = t.muted },
    inactive_tab_hover = { bg_color = t.surface, fg_color = t.tint, italic = true },
    new_tab = { bg_color = t.bar, fg_color = t.muted },
    new_tab_hover = { bg_color = t.surface, fg_color = t.accent },
  }
  colors.split = t.line
  colors.visual_bell = t.tint
  colors.compose_cursor = t.tint
  t.colors = colors
  t.frame = {
    active_titlebar_bg = t.bar,
    inactive_titlebar_bg = t.bar,
    active_titlebar_fg = t.muted,
    inactive_titlebar_fg = t.muted,
    active_titlebar_border_bottom = t.line,
    inactive_titlebar_border_bottom = t.line,
    button_bg = t.bar,
    button_fg = t.muted,
    button_hover_bg = t.surface,
    button_hover_fg = t.accent,
    border_left_width = '0.5cell',
    border_right_width = '0.5cell',
    border_top_height = '0.25cell',
    border_bottom_height = '0.25cell',
    border_left_color = t.line,
    border_right_color = t.line,
    border_top_color = t.line,
    border_bottom_color = t.line,
  }
  t.gradient_config = {
    orientation = 'Vertical', colors = t.gradient,
    interpolation = 'Linear', blend = 'Oklab', noise = 32,
  }
end

for key in pairs(themes) do
  load_theme(key)
end

local manual, applied = nil, {}

local function is_light()
  if latitude and longitude and wezterm.time then
    local ok, sun = pcall(function()
      return wezterm.time.now():sun_times(latitude, longitude)
    end)
    if ok and sun then
      if sun.up == true then return true end
      if sun.up == false then return false end
    end
  end
  local appearance = 'Dark'
  if wezterm.gui and wezterm.gui.get_appearance then
    local ok, value = pcall(wezterm.gui.get_appearance)
    if ok and value then appearance = value end
  end
  return appearance:find('Light') ~= nil
end

local function wanted_theme()
  if manual and themes[manual] then return manual end
  if themes[theme] then return theme end
  return is_light() and day_theme or night_theme
end

local function apply_theme(window, key)
  local t = themes[key]
  local overrides = window:get_config_overrides() or {}
  overrides.colors = t.colors
  overrides.window_frame = t.frame
  overrides.window_background_gradient = t.gradient_config
  window:set_config_overrides(overrides)
end

local function sync_theme(window)
  local key = wanted_theme()
  if window then
    local id = window:window_id()
    if applied[id] ~= key then
      applied[id] = key
      apply_theme(window, key)
    end
  end
  if wezterm.gui and wezterm.gui.gui_windows then
    local ok, windows = pcall(wezterm.gui.gui_windows)
    if ok then
      for _, w in ipairs(windows) do
        local id = w:window_id()
        if applied[id] ~= key then
          applied[id] = key
          apply_theme(w, key)
        end
      end
    end
  end
end

wezterm.on('window-config-reloaded', function(window)
  sync_theme(window)
end)

wezterm.on('nexus.theme', function(window, pane)
  local choices = {}
  for key, t in pairs(themes) do
    table.insert(choices, { id = key, label = t.name .. '  (' .. t.mode .. ')' })
  end
  window:perform_action(act.InputSelector {
    title = 'NEXUS // theme', fuzzy = true, choices = choices,
    action = wezterm.action_callback(function(_, _, id)
      if id and themes[id] then
        manual = id
        sync_theme(window)
      end
    end),
  }, pane)
end)

wezterm.on('nexus.theme-next', function(window)
  manual = wanted_theme() == 'aura' and 'daylight' or 'aura'
  sync_theme(window)
end)

--------------------------------------------------------------------------------
-- LDR ? — keybinding help; Enter runs the highlighted action
--------------------------------------------------------------------------------
local help = {
  { 'c', 'new tab', function() return act.SpawnTab 'CurrentPaneDomain' end },
  { 'w', 'tab navigator', function() return act.ShowTabNavigator end },
  { 'q', 'split vertical', function() return act.SplitVertical { domain = 'CurrentPaneDomain' } end },
  { 'W', 'split horizontal', function() return act.SplitHorizontal { domain = 'CurrentPaneDomain' } end },
  { 'h/j/k/l', 'focus pane' },
  { 'z', 'zoom pane', function() return act.TogglePaneZoomState end },
  { 'x', 'close pane', function() return act.CloseCurrentPane { confirm = true } end },
  { 'r', 'resize mode', function() return act.ActivateKeyTable { name = 'resize_pane', one_shot = false } end },
  { '[', 'copy mode', function() return act.ActivateCopyMode end },
  { ':', 'command palette', function() return act.ActivateCommandPalette end },
  { 's', 'workspace launcher', function() return act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' } end },
  { 't', 'theme picker', function() return act.EmitEvent 'nexus.theme' end },
  { 'T', 'next theme', function() return act.EmitEvent 'nexus.theme-next' end },
  { 'L', 'reload config', function() return act.ReloadConfiguration end },
}

wezterm.on('nexus.help', function(window, pane)
  local choices = {}
  for i, item in ipairs(help) do
    table.insert(choices, { id = tostring(i), label = 'LDR ' .. item[1] .. '   ' .. item[2] })
  end
  window:perform_action(act.InputSelector {
    title = 'NEXUS // keys  (Enter runs)', fuzzy = true, choices = choices,
    action = wezterm.action_callback(function(win, pn, id)
      local item = help[tonumber(id or '') or -1]
      if item and item[3] then
        win:perform_action(item[3](), pn)
      end
    end),
  }, pane)
end)

wezterm.on('augment-command-palette', function()
  return {
    { brief = 'NEXUS: keybinding help', icon = glyph.eye, action = act.EmitEvent 'nexus.help' },
    { brief = 'NEXUS: theme picker', icon = glyph.palette, action = act.EmitEvent 'nexus.theme' },
  }
end)

--------------------------------------------------------------------------------
-- Window / terminal
--------------------------------------------------------------------------------
local initial = wanted_theme()
config.colors = themes[initial].colors
config.window_frame = themes[initial].frame
config.window_background_gradient = themes[initial].gradient_config
config.window_background_opacity = themes[initial].opacity
config.color_scheme_dirs = { dir .. '/colors' }

config.default_prog = { shell }
config.default_workspace = 'main'
config.font = wezterm.font_with_fallback({
  { family = font }, { family = font, scale = 1.15 },
})
config.font_size = font_size
config.line_height = 1.15
config.harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' }
config.scrollback_lines = 10000
config.inactive_pane_hsb = { saturation = 0.8, brightness = 0.9 }
config.default_cursor_style = 'BlinkingBar'
config.cursor_blink_rate = 900
config.enable_scroll_bar = false
config.window_decorations = 'RESIZE'
config.window_close_confirmation = 'AlwaysPrompt'
config.window_padding = {
  left = '1cell', right = '1cell', top = '0.5cell', bottom = '0.25cell',
}
config.tab_bar_at_bottom = true
config.use_fancy_tab_bar = true
config.show_tab_index_in_tab_bar = false
config.status_update_interval = 1000
config.automatically_reload_config = true
config.term = 'wezterm'

-- Keep plain typing untouched: this is the fix for `/` and `§`.
config.enable_kitty_keyboard = false
config.enable_csi_u_key_encoding = false

if wezterm.target_triple:find('apple') then
  config.macos_window_background_blur = 24
elseif wezterm.target_triple:find('windows') then
  config.win32_system_backdrop = 'Acrylic'
else
  config.wayland_window_background_blur = true
end

--------------------------------------------------------------------------------
-- Chrome — no subprocesses, no polling, just cheap strings
--------------------------------------------------------------------------------
local function basename(path)
  return (tostring(path):gsub('^(.*[/\\])(.*)$', '%2'))
end

wezterm.on('update-status', function(window, pane)
  local c = window:effective_config().colors or {}
  local accent = c.cursor_bg or themes.aura.accent
  local muted = (c.tab_bar and c.tab_bar.inactive_tab and c.tab_bar.inactive_tab.fg_color)
    or themes.aura.muted
  local label = window:active_workspace() or 'main'
  if window:active_key_table() then
    label = window:active_key_table():upper()
  elseif window:leader_is_active() then
    label = 'LDR'
  end
  local cwd = pane:get_current_working_dir()
  local path = type(cwd) == 'string' and cwd or (cwd and cwd.file_path) or ''
  window:set_left_status(wezterm.format {
    { Foreground = { Color = accent } },
    { Text = ' ' .. glyph.table .. ' ' .. label .. '  ' },
  })
  window:set_right_status(wezterm.format {
    { Foreground = { Color = muted } },
    { Text = glyph.folder .. ' ' .. basename(path)
      .. '   ' .. glyph.clock .. ' ' .. wezterm.strftime('%H:%M') .. ' ' },
  })
end)

wezterm.on('format-tab-title', function(tab, _, _, conf, hover, max_width)
  local tb = conf.colors.tab_bar or {}
  local style = tab.is_active and (tb.active_tab or {})
    or ((hover and tb.inactive_tab_hover) or tb.inactive_tab or {})
  local custom = tab.tab_title or ''
  local title = (custom ~= '' and custom)
    or (tab.active_pane and tab.active_pane.title) or 'shell'
  return {
    { Background = { Color = style.bg_color or '#000000' } },
    { Foreground = { Color = style.fg_color or '#ffffff' } },
    { Text = string.format(' %d  %s ', tab.tab_index + 1,
      wezterm.truncate_right(title, math.max(8, (max_width or 24) - 6))) },
  }
end)

--------------------------------------------------------------------------------
-- Keys — every binding has a modifier; plain keys are never intercepted
--------------------------------------------------------------------------------
local L, S = 'LEADER', 'LEADER|SHIFT'
config.leader = { key = 'e', mods = 'ALT', timeout_milliseconds = 1200 }
config.keys = {
  -- discovery
  { key = '?', mods = S, action = act.EmitEvent 'nexus.help' },
  { key = '[', mods = L, action = act.ActivateCopyMode },
  { key = ':', mods = L, action = act.ActivateCommandPalette },
  { key = 't', mods = L, action = act.EmitEvent 'nexus.theme' },
  { key = 'T', mods = S, action = act.EmitEvent 'nexus.theme-next' },
  { key = 'L', mods = S, action = act.ReloadConfiguration },
  -- tabs
  { key = 'c', mods = L, action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'w', mods = L, action = act.ShowTabNavigator },
  { key = 'a', mods = L, action = act.ActivateLastTab },
  { key = 'p', mods = L, action = act.ActivateTabRelative(-1) },
  { key = 'n', mods = L, action = act.ActivateTabRelative(1) },
  { key = ',', mods = L, action = act.PromptInputLine {
    description = 'Rename tab > ',
    action = wezterm.action_callback(function(window, _, line)
      if line and line ~= '' then
        window:active_tab():set_title(line)
      end
    end),
  } },
  -- panes
  { key = 'q', mods = L, action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'W', mods = S, action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = 'h', mods = L, action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = L, action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = L, action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = L, action = act.ActivatePaneDirection 'Right' },
  { key = 'z', mods = L, action = act.TogglePaneZoomState },
  { key = 'x', mods = L, action = act.CloseCurrentPane { confirm = true } },
  { key = 'r', mods = L, action = act.ActivateKeyTable { name = 'resize_pane', one_shot = false } },
  -- workspaces
  { key = 's', mods = L, action = act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' } },
  -- tmux-style escape hatch
  { key = 'a', mods = 'LEADER|CTRL', action = act.SendKey { key = 'a', mods = 'CTRL' } },
}
for i = 1, 9 do
  table.insert(config.keys, {
    key = tostring(i), mods = L, action = act.ActivateTab(i - 1),
  })
end

config.key_tables = {
  resize_pane = {
    { key = 'h', action = act.AdjustPaneSize { 'Left', 2 } },
    { key = 'j', action = act.AdjustPaneSize { 'Down', 1 } },
    { key = 'k', action = act.AdjustPaneSize { 'Up', 1 } },
    { key = 'l', action = act.AdjustPaneSize { 'Right', 2 } },
    { key = 'LeftArrow', action = act.AdjustPaneSize { 'Left', 2 } },
    { key = 'DownArrow', action = act.AdjustPaneSize { 'Down', 1 } },
    { key = 'UpArrow', action = act.AdjustPaneSize { 'Up', 1 } },
    { key = 'RightArrow', action = act.AdjustPaneSize { 'Right', 2 } },
    { key = 'Escape', action = 'PopKeyTable' },
    { key = 'Enter', action = 'PopKeyTable' },
  },
}

return config
