#!/bin/bash
# Copy the login screen to /etc/greetd/netrunner, where the greeter user can read it.
# Usage: sudo greet/install.sh
set -eu
here=$(dirname "$(readlink -f "$0")")
root=$(dirname "$here")
dest=/etc/greetd/netrunner
die() { echo "$*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "Needs root: sudo $0"
[ -d /etc/greetd ] || die "greetd isn't installed."

rm -rf "$dest"
mkdir -p "$dest/lock"
cp -r "$root"/{greet.qml,greet,components,config,flavor,fonts,services} "$dest/"
cp "$root"/lock/*.qml "$root"/lock/wallpaper.png "$dest/lock/"
chown -R root:root "$dest"
chmod -R u=rwX,go=rX "$dest"

echo "Installed to $dest. Start it from your greeter's Hyprland config:"
echo
echo "  hl.exec_cmd('XDG_CACHE_HOME=\"\$XDG_RUNTIME_DIR/cache\" qs -n -p $dest/greet.qml || regreet; hyprctl dispatch \"hl.dsp.exit()\"')"
