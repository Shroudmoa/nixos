local modkey = "Mod4"
local terminal = "alacritty"
-- local tags = { "1", "2", "3", "4", "5", "6", "7", "8", "9" }
-- local tags = { "壱", "弐", "参", "肆", "伍", "陸", "漆", "捌", "玖" }
local tags = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX" }

local colors = {
    fg = "#e4d7f5",
    bg = "#0c0712",
    surface = "#1a1024",
    blue = "#8060b5",
    teal = "#6d3b70",
    mauve = "#b56bd4",
    red = "#e04462",
    yellow = "#d99b82",
    grey = "#57445f",
}

local blocks = {
    oxwm.bar.block.datetime({
        format = " 󰥔 {} ",
        date_format = "%H:%M",
        interval = 30,
        color = colors.mauve,
        underline = false,
    }),

    oxwm.bar.block.static({
        text = "  │  ",
        interval = 999999,
        color = colors.grey,
        underline = false,
    }),

    oxwm.bar.block.ram({
        format = "󰍛 {used}/{total} GB ",
        interval = 5,
        color = colors.red,
        underline = false,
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

-- Bar
oxwm.bar.set_font("monospace:style=Bold:size=10")
oxwm.bar.set_position("top")
oxwm.bar.set_blocks(blocks)
oxwm.bar.set_scheme_normal(colors.grey, colors.bg, colors.surface)
oxwm.bar.set_scheme_occupied(colors.fg, colors.bg, colors.blue)
oxwm.bar.set_scheme_selected(colors.bg, colors.blue, colors.mauve)
oxwm.bar.set_scheme_urgent(colors.bg, colors.red, colors.red)

-- Launchers / apps
oxwm.key.bind({ modkey }, "Return", oxwm.spawn_terminal())
oxwm.key.bind({ modkey }, "D", oxwm.spawn({ "sh", "-c", "rofi -show drun" }))
oxwm.key.bind({ modkey }, "V", oxwm.spawn({ "sh", "-c", "rofi -show clipboard" }))
oxwm.key.bind({ modkey }, "T", oxwm.spawn({ "sh", "-c", "rofi -show dictapi -theme ~/.config/rofi/dict.rasi" }))
oxwm.key.bind({ modkey }, "G", oxwm.spawn({ "sh", "-c", "rofi -show deutschapi -theme ~/.config/rofi/dict.rasi" }))
oxwm.key.bind({ modkey, "Shift" }, "G", oxwm.spawn({ "sh", "-c", "rofi -show dict -theme ~/.config/rofi/dict.rasi" }))
oxwm.key.bind({ modkey }, "B", oxwm.spawn({ "sh", "-c", "xdg-open https://github.com" }))
oxwm.key.bind({ modkey }, "X", oxwm.spawn({ "sh", "-c", "rofi -show power" }))
oxwm.key.bind({ modkey, "Shift" }, "O", oxwm.spawn({ "sh", "-c", "rofi -show audio" }))
oxwm.key.bind({ modkey, "Shift" }, "W", oxwm.spawn({ "sh", "-c", "rofi -show wifi" }))
oxwm.key.bind({ modkey, "Shift" }, "B", oxwm.spawn({ "sh", "-c", "rofi -show bluetooth" }))
oxwm.key.bind({ modkey, "Shift" }, "C", oxwm.spawn({ "sh", "-c", "$HOME/.config/scripts/rofi-calc.sh" }))
oxwm.key.bind({ modkey, "Shift" }, "N", oxwm.spawn({ "sh", "-c", "rofi -show notes -theme ~/.config/rofi/dict.rasi" }))
oxwm.key.bind({ modkey }, "M", oxwm.spawn({ "sh", "-c", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" }))

-- Window management
oxwm.key.bind({ modkey, "Shift" }, "Q", oxwm.client.kill())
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
oxwm.key.bind({ modkey }, "I", oxwm.inc_num_master(1))
oxwm.key.bind({ modkey }, "P", oxwm.inc_num_master(-1))

-- Monitors (only useful when Xorg sees the GPU outputs)
oxwm.key.bind({ modkey }, "H", oxwm.monitor.focus(-1))
oxwm.key.bind({ modkey }, "L", oxwm.monitor.focus(1))
oxwm.key.bind({ modkey, "Shift" }, "H", oxwm.monitor.tag(-1))
oxwm.key.bind({ modkey, "Shift" }, "L", oxwm.monitor.tag(1))

-- Lock screen (fast, dark i3lock)
oxwm.key.bind({ modkey, "Control" }, "L", oxwm.spawn({ "sh", "-c", "$HOME/.config/scripts/i3lock.sh" }))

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
-- oxwm only keeps the full command for { "sh", "-c", "..." }; any other
-- table is truncated to its first element, so always use the sh -c form.
local function sh(cmd) return oxwm.spawn({ "sh", "-c", cmd }) end
oxwm.key.bind({}, "XF86AudioRaiseVolume", sh("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"))
oxwm.key.bind({}, "XF86AudioLowerVolume", sh("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
oxwm.key.bind({}, "XF86AudioMute", sh("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
oxwm.key.bind({}, "XF86MonBrightnessUp", sh("brightnessctl set 10%+"))
oxwm.key.bind({}, "XF86MonBrightnessDown", sh("brightnessctl -n5% set 10%-"))
-- Same controls on Super+F-keys for keyboards without media keys
oxwm.key.bind({ modkey }, "F7", sh("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
oxwm.key.bind({ modkey }, "F8", sh("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
oxwm.key.bind({ modkey }, "F9", sh("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"))
oxwm.key.bind({ modkey }, "F5", sh("brightnessctl -n5% set 10%-"))
oxwm.key.bind({ modkey }, "F6", sh("brightnessctl set 10%+"))

-- Window manager
oxwm.key.bind({ modkey, "Shift", "Alt" }, "Q", oxwm.quit())
oxwm.key.bind({ modkey, "Shift" }, "R", oxwm.restart())
oxwm.key.bind({ modkey, "Shift" }, "S", oxwm.spawn({ "sh", "-c", "flameshot gui" }))
