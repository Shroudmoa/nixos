---@module 'oxwm'
-------------------------------------------------------------------------------
-- OXWM config — X11 session (GDM -> oxwm)
-------------------------------------------------------------------------------
-- Reload with Mod+Shift+R after editing. Fuzzel stays the launcher for niri
-- (Wayland); rofi is the X11 launcher used here.
-------------------------------------------------------------------------------

local modkey = "Mod4"
local terminal = "alacritty"

local colors = {
    fg = "#cdd6f4",
    bg = "#11111b",
    surface = "#313244",
    blue = "#89b4fa",
    teal = "#94e2d5",
    mauve = "#cba6f7",
    red = "#f38ba8",
    yellow = "#f9e2af",
    grey = "#6c7086",
}

local tags = { "1", "2", "3", "4", "5", "6", "7", "8", "9" }

local blocks = {
    -- oxwm.bar.block.static({
    --     text = " ",
    --     interval = 999999,
    --     color = colors.grey,
    --     underline = false,
    -- }),
    -- oxwm.bar.block.datetime({
    --     format = "{}",
    --     date_format = "%a %d %b %R",
    --     interval = 30,
    --     color = colors.teal,
    --     underline = false,
    -- }),
    -- oxwm.bar.block.static({
    --     text = " ",
    --     interval = 999999,
    --     color = colors.grey,
    --     underline = false,
    -- }),
    -- oxwm.bar.block.systray({
    --     color = colors.grey,
    --     underline = false,
    -- }),
    oxwm.bar.block.datetime({
        format = "{}",
        date_format = "%H:%M",
        interval = 60,
        color = "#0db9d7",
        underline = true,
    }),
    oxwm.bar.block.ram({
        format = "RAM: {used}/{total} GB",
        interval = 5,
        color = "#7aa2f7",
        underline = true,
    }),
}

-- Basics
oxwm.set_terminal(terminal)
oxwm.set_modkey(modkey)
oxwm.set_tags(tags)
oxwm.set_layout("tiling")
oxwm.set_floating_position("center")
oxwm.auto_tile(true)
oxwm.tiled_resize_mode(true)
oxwm.tag.set_back_and_forth(true)

-- Layout symbols
oxwm.set_layout_symbol("tiling", "[T]")
oxwm.set_layout_symbol("normie", "[F]")
oxwm.set_layout_symbol("tabbed", "[=]")
oxwm.set_layout_symbol("grid", "[G]")
oxwm.set_layout_symbol("monocle", "[M]")

-- Appearance
oxwm.border.set_width(2)
oxwm.border.set_focused_color(colors.blue)
oxwm.border.set_unfocused_color(colors.surface)
oxwm.gaps.set_enabled(true)
oxwm.gaps.set_smart(true)
oxwm.gaps.set_inner(8, 8)
oxwm.gaps.set_outer(8, 8)

-- Window rules
oxwm.rule.add({ class = "Alacritty", tag = 1 })
oxwm.rule.add({ class = "Firefox", tag = 2 })
oxwm.rule.add({ class = "Zen", tag = 2 })
oxwm.rule.add({ class = "Librewolf", tag = 2 })
oxwm.rule.add({ instance = "mpv", floating = true })
oxwm.rule.add({ title = "Picture-in-Picture", floating = true })

-- Bar
oxwm.bar.set_font("monospace:style=Bold:size=10")
oxwm.bar.set_position("top")
oxwm.bar.set_blocks(blocks)
oxwm.bar.set_scheme_normal(colors.grey, colors.bg, colors.surface)
oxwm.bar.set_scheme_occupied(colors.fg, colors.bg, colors.blue)
oxwm.bar.set_scheme_selected(colors.bg, colors.blue, colors.mauve)
oxwm.bar.set_scheme_urgent(colors.bg, colors.red, colors.red)

-------------------------------------------------------------------------------
-- Keybindings
-------------------------------------------------------------------------------
-- Launchers / apps
oxwm.key.bind({ modkey }, "Return", oxwm.spawn_terminal())
oxwm.key.bind({ modkey }, "D", oxwm.spawn({ "sh", "-c", "rofi -show drun" }))
oxwm.key.bind({ modkey }, "B", oxwm.spawn({ "sh", "-c", "xdg-open https://github.com" }))
oxwm.key.bind({ modkey }, "M", oxwm.spawn({ "wpctl", "set-mute", "53", "toggle" }))
oxwm.key.bind({ modkey, "Shift" }, "S", oxwm.spawn({ "sh", "-c", "maim -s | xclip -selection clipboard -t image/png" }))

-- No monitors.sh binding: xrandr geometry changes crash oxwm 0.12.0 in
-- updateGeom() (Zig integerOverflow). GDM sessionCommands runs
-- oxwm-monitors.sh before oxwm starts, so the layout is already in place.

-- Window management
oxwm.key.bind({ modkey }, "Q", oxwm.client.kill())
oxwm.key.bind({ modkey, "Shift" }, "F", oxwm.client.toggle_fullscreen())
oxwm.key.bind({ modkey, "Shift" }, "Space", oxwm.client.toggle_floating())
oxwm.key.bind({ modkey }, "J", oxwm.client.focus_stack(1))
oxwm.key.bind({ modkey }, "K", oxwm.client.focus_stack(-1))
oxwm.key.bind({ modkey, "Shift" }, "J", oxwm.client.move_stack(1))
oxwm.key.bind({ modkey, "Shift" }, "K", oxwm.client.move_stack(-1))
-- On the German layout the physical / key reports "7" (unshifted) to oxwm,
-- so bind both spellings to make Super+Shift+/ work.
oxwm.key.bind({ modkey, "Shift" }, "Slash", oxwm.show_keybinds())
oxwm.key.bind({ modkey, "Shift" }, "7", oxwm.show_keybinds())

-- Layouts / gaps / bar
oxwm.key.bind({ modkey }, "F", oxwm.layout.set("normie"))
oxwm.key.bind({ modkey }, "C", oxwm.layout.set("tiling"))
oxwm.key.bind({ modkey }, "N", oxwm.layout.cycle())
oxwm.key.bind({ modkey }, "A", oxwm.toggle_gaps())
oxwm.key.bind({ modkey }, "S", oxwm.toggle_bar())
-- oxwm.key.bind({ "Control" }, "H", oxwm.set_master_factor(-5))
-- oxwm.key.bind({ "Control" }, "L", oxwm.set_master_factor(5))
oxwm.key.bind({ modkey }, "I", oxwm.inc_num_master(1))
oxwm.key.bind({ modkey }, "P", oxwm.inc_num_master(-1))

-- Monitors (only useful when Xorg sees the GPU outputs)
oxwm.key.bind({ modkey }, "H", oxwm.monitor.focus(-1))
oxwm.key.bind({ modkey }, "L", oxwm.monitor.focus(1))
oxwm.key.bind({ modkey, "Shift" }, "H", oxwm.monitor.tag(-1))
oxwm.key.bind({ modkey, "Shift" }, "L", oxwm.monitor.tag(1))

-- Tags
for i = 1, 9 do
    local key = tostring(i)
    local index = i - 1
    oxwm.key.bind({ modkey }, key, oxwm.tag.view(index))
    oxwm.key.bind({ modkey, "Shift" }, key, oxwm.tag.move_to(index))
    oxwm.key.bind({ modkey, "Control" }, key, oxwm.tag.toggleview(index))
    oxwm.key.bind({ modkey, "Control", "Shift" }, key, oxwm.tag.toggletag(index))
end

-- Media keys
oxwm.key.bind({}, "XF86AudioRaiseVolume", oxwm.spawn({ "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "0.05+" }))
oxwm.key.bind({}, "XF86AudioLowerVolume", oxwm.spawn({ "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "0.05-" }))
oxwm.key.bind({}, "XF86AudioMute", oxwm.spawn({ "wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle" }))
oxwm.key.bind({}, "XF86MonBrightnessUp", oxwm.spawn({ "brightnessctl", "set", "+10%" }))
oxwm.key.bind({}, "XF86MonBrightnessDown", oxwm.spawn({ "brightnessctl", "set", "10%-" }))

-- Window manager
oxwm.key.bind({ modkey, "Shift" }, "Q", oxwm.quit())
oxwm.key.bind({ modkey, "Shift" }, "R", oxwm.restart())
oxwm.key.bind({ modkey, "Shift" }, "S", oxwm.spawn({"sh", "-c", "maim -s | xclip -selection clipboard -t image/png"}))
-- No autostart here: running xrandr after startup crashed oxwm 0.12.0 in
-- updateGeom() (SIGABRT / integerOverflow). Monitor layout is handled before
-- the WM starts by oxwm-monitors.sh via GDM sessionCommands.
