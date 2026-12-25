# Cyberpunk 2077 inspired Quickshell config

A desktop shell for Hyprland that looks like the menus in Cyberpunk 2077.
Red for structure, cyan for live values, yellow when something needs you.

![Dashboard](screenshots/dashboard.jpg)

## This is vibecoded

All of it. The code, the README and the screenshots were made by an AI
(Claude, through Claude Code). A human said what they wanted, looked at the
result and asked for changes, but didn't write the code.

It works on the laptop it was made on. Read it before you trust it, **especially
the lock screen and the admin window**: they handle your password, and nobody has done
a security review of them. If you need a lock screen you can rely on, use hyprlock.

## What's in it

- **Bar**: CPU, battery, RAM, workspaces, media, tray, network, volume, clock
- **Dashboard**: fills the screen on empty workspaces, goes away when you open a window
- **Launcher**: search and run apps
- **Mixer**: volume per app, inputs, default devices, card profiles
- **Side panel**: sliders, system load, Wi-Fi, Bluetooth, notifications
- **Bluetooth**: pair, connect and forget devices, with battery levels (left, right
  and case for Fast Pair earbuds)
- **Power menu**: hold to confirm
- **Admin window**: asks for your password when an app or `run0` wants root
- **Lock screen**: every character you type drops a random code in a slot
- Notifications, and a popup for volume and brightness
- **Boot screen**: a matching Plymouth theme, including the disk password prompt

| | |
|---|---|
| ![Launcher](screenshots/launcher.jpg) | ![Mixer](screenshots/mixer.jpg) |
| ![Side panel](screenshots/deck.jpg) | ![Power menu](screenshots/session.jpg) |
| ![Lock screen](screenshots/lock.jpg) | |

The Wi-Fi networks, messages and mixer apps in the screenshots are made up.

## What you need

- [Quickshell](https://quickshell.org) (made with 0.3.2)
- Hyprland (made with 0.57, Lua config)
- PipeWire and WirePlumber, for sound and the mixer
- NetworkManager, for Wi-Fi
- BlueZ, for Bluetooth
- UPower, for the battery
- `brightnessctl`, for screen brightness

Optional: `tuned-ppd` or `power-profiles-daemon` for the profile switch,
`python-gobject` for left/right battery levels of Fast Pair earbuds,
`hypridle` to lock when idle, and `kitty` for terminal apps (or change
`terminal` in `config/Theme.qml`).

GPU stats only work with amdgpu. Things your machine doesn't have, like a
battery, a backlight or hibernation, are meant to stay hidden.

## Setup

Put this folder at `~/.config/quickshell` and run `qs`.

The shortcuts live in your Hyprland config, not in here. These are the ones I use:

```lua
hl.bind("SUPER + D",      hl.dsp.exec_cmd("qs ipc call ui toggle launcher"))
hl.bind("SUPER + A",      hl.dsp.exec_cmd("qs ipc call ui toggle deck"))
hl.bind("SUPER + X",      hl.dsp.exec_cmd("qs ipc call ui toggle mixer"))
hl.bind("SUPER + Escape", hl.dsp.exec_cmd("qs ipc call ui toggle session"))
hl.bind("SUPER + L",      hl.dsp.exec_cmd("~/.config/quickshell/lock.sh"))

-- shows the brightness popup
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+; qs ipc call osd brightness"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-; qs ipc call osd brightness"))
```

Start it on login by running `qs -d` from your Hyprland autostart. Also set
`misc.allow_session_lock_restore = true`, so the lock screen can come back if it
crashes. To lock from hypridle, use `lock_cmd = ~/.config/quickshell/lock.sh`.

## Admin window

Apps that need root get the window by themselves, through polkit. Only one program
can do this at a time, so turn off other polkit agents (such as `hyprpolkitagent`).

In the terminal, `run0` uses it too. It comes with systemd and does much the same as
`sudo`. To use it out of habit, add this to `~/.config/nushell/config.nu`:

```nu
alias sudo = ^run0
```

The window can't show which command `run0` is about to run. Some `sudo` options and
your environment variables don't carry over either; `^sudo` is still the real one.

By default, Arch locks your account for 10 minutes after three failed logins, and
pressing Deny counts as one. To allow more, set `deny` in `/etc/security/faillock.conf`.

## Boot screen

![Disk password and reboot screens](screenshots/boot.jpg)

Optional, and the one part that touches your system. Look at it first, no root
or reboot needed (it opens in a window and closes by itself):

```sh
plymouth/preview.sh password   # or boot, shutdown, reboot
sudo plymouth/install.sh
```

> [!WARNING]
> `plymouth/install.sh` only works on **Arch Linux with mkinitcpio**. Don't run it on
> other distros, or if you use dracut or booster. There you'd have to copy
> `plymouth/netrunner` to your Plymouth themes and rebuild the boot image yourself.
>
> It replaces your boot image, so keep a live USB around in case something goes wrong.

Plymouth has to be set up already: the `plymouth` hook in `/etc/mkinitcpio.conf`, and
`splash` on the kernel command line. If the build fails, the installer puts the old
boot image back. If the boot screen ever gets in your way, press Esc to see the plain
text version.

After changing colours, run `qs -p plymouth.qml` to redraw its images.

## Terminal

There's a matching kitty theme. Add this line to `~/.config/kitty/kitty.conf`:

```
include ~/.config/quickshell/kitty/netrunner.conf
```

It uses the Adwaita Mono font (`adwaita-fonts` on Arch). The faint graphics in the
corner come from `kitty.qml`; run `qs -p kitty.qml` to redraw them after changing colours.

For Nushell there's a prompt and colours too. Add this to `~/.config/nushell/config.nu`:

```nu
source ~/.config/quickshell/nushell/netrunner.nu
```

## Make it yours

Colours, sizes, animation speed and the lock wallpaper are all in
`config/Theme.qml`. Set `showFlavor` to `false` to hide the decorative bits.

| Folder | What's there |
|---|---|
| `modules/` | bar, dashboard, launcher, mixer and the other windows |
| `sections/` | blocks shared by the dashboard and side panel |
| `components/` | buttons, sliders, bars, panels |
| `flavor/` | barcodes, hazard stripes, small print |
| `services/` | system stats, audio, network, Bluetooth, notifications |
| `lock/` | the lock screen, which runs as its own process |
| `elevate/` | the admin window |
| `plymouth/` | the boot screen, its preview and its installer |
| `kitty/` | the terminal theme |
| `nushell/` | the prompt and colours for Nushell |

## Credits

- Look and feel: Cyberpunk 2077 by CD PROJEKT RED. This is an unofficial fan
  project and isn't connected to them.
- Font: [Rajdhani](https://github.com/itfoundry/rajdhani), SIL Open Font License
  (see `fonts/OFL.txt`)
- Wallpaper: [wallhaven wy1lyr](https://wallhaven.cc/w/wy1lyr). It belongs to its
  artist, not to this project.
