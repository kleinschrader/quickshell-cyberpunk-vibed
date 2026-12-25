# Hyprland changes

Everything I changed in Hyprland to match the shell. None of it is applied by
cloning this repo, so do it once per machine. Made with Hyprland 0.57 and its Lua
config; the old `hyprland.conf` format needs different syntax.

Make a copy of your config first:

```sh
cp ~/.config/hypr/hyprland.lua ~/.config/hypr/hyprland.lua.bak
```

## hyprland.lua

Paste this at the **end** of `~/.config/hypr/hyprland.lua`. Later settings win, so
it overrides the look you have now and leaves the rest alone.

```lua
-- Look: red borders, square corners, soft red glow
hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 20,
        border_size = 2,
        col = {
            active_border   = "rgba(ff5a50ff)",
            inactive_border = "rgba(5c2424cc)",
        },
    },
    decoration = {
        rounding = 0,
        shadow = {
            enabled        = true,
            range          = 14,
            render_power   = 3,
            color          = "rgba(ff5a5040)",
            color_inactive = "rgba(0d070980)",
        },
    },
    misc = {
        allow_session_lock_restore = true, -- lets the lock screen restart if it crashes
    },
})

-- Dark GTK apps
hl.env("GTK_THEME", "Adwaita:dark")

-- Start with the desktop
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("qs -d")
    hl.exec_cmd("hypridle")
end)

-- Shell
hl.bind("SUPER + D",      hl.dsp.exec_cmd("qs ipc call ui toggle launcher"))
hl.bind("SUPER + A",      hl.dsp.exec_cmd("qs ipc call ui toggle deck"))
hl.bind("SUPER + X",      hl.dsp.exec_cmd("qs ipc call ui toggle mixer"))
hl.bind("SUPER + Escape", hl.dsp.exec_cmd("qs ipc call ui toggle session"))
hl.bind("SUPER + L",      hl.dsp.exec_cmd("~/.config/quickshell/lock.sh"))
hl.bind("SUPER + F",      hl.dsp.window.fullscreen())

-- Laptop only: lock when the lid closes
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("loginctl lock-session"), { locked = true })

-- Laptop only: brightness keys that show the popup
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+; qs ipc call osd brightness"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-; qs ipc call osd brightness"), { locked = true, repeating = true })
```

Then remove what it replaces further up, or things run twice:

- older binds on the same keys. The default config already has the brightness keys
- older autostart lines for `hyprpaper`, `hypridle`, or another bar, notification
  daemon or polkit agent (waybar, mako, dunst, `hyprpolkitagent`)

I also removed two default binds: `SUPER + R` (the old launcher, now `SUPER + D`) and
`SUPER + P` (pseudo tiling). Keeping them does no harm. Gaps, blur and animations are
still Hyprland's defaults.

Check for mistakes with `hyprctl configerrors`. Log out and back in for the autostart
and the GTK theme.

## Wallpaper

`~/.config/hypr/hyprpaper.conf`. Use your own monitor name from `hyprctl monitors`,
with one `wallpaper` block per monitor:

```
wallpaper {
	monitor = eDP-1
	path = ~/.config/quickshell/lock/wallpaper.png
}

splash = false
```

That file is 2560x1440. On a 4K screen, get the
[original](https://wallhaven.cc/w/wy1lyr) and point `path` at it.

## Idle

`~/.config/hypr/hypridle.conf` dims at 1:00, turns the screen off at 2:00, locks at
2:30 and suspends at 5:00. On a desktop, leave out the "Dim" block, and probably
"Suspend" too:

```
general {
    lock_cmd = ~/.config/quickshell/lock.sh
    # Lock before every suspend: idle, lid or power menu
    before_sleep_cmd = loginctl lock-session
    after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'
    # Hold the suspend back until the screen is really locked
    inhibit_sleep = 3
}

# Dim
listener {
    timeout = 60
    on-timeout = brightnessctl -q -s set 5%
    on-resume = brightnessctl -q -r
}

# Screen off
listener {
    timeout = 120
    on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'
    on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'
}

# Lock
listener {
    timeout = 150
    on-timeout = loginctl lock-session
}

# Suspend
listener {
    timeout = 300
    on-timeout = systemctl suspend
}
```

Apps that ask to stay awake, such as a playing video, pause all of this.
