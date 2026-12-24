#!/bin/bash
# Show the boot theme in a window, without root and without rebooting.
# Usage: plymouth/preview.sh [boot|password|shutdown|reboot]
# Runs Plymouth in its own namespaces, so nothing on the system changes.
[ "$PREVIEW_INSIDE" ] || PREVIEW_INSIDE=1 exec unshare -rmn --pid --fork --mount-proc "$0" "$@"

here=$(dirname "$(readlink -f "$0")")
what=${1:-boot}
seconds=${SECONDS_SHOWN:-10}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Our theme and settings, only visible in here
mkdir "$tmp"/{themes,etc,run,state}
cp -r /usr/share/plymouth/themes/{text,details} "$here/netrunner" "$tmp/themes/"
printf '[Daemon]\nTheme=netrunner\nShowDelay=0\n' > "$tmp/etc/plymouthd.conf"
mount --bind "$tmp/themes" /usr/share/plymouth/themes
mount --bind "$tmp/etc" /etc/plymouth
mount --bind "$tmp/state" /var/lib/plymouth
[ -d /run/plymouth ] && mount --bind "$tmp/run" /run/plymouth
# The boot image only has the simpler of the two text renderers
[ -e /usr/lib/plymouth/label-pango.so ] && mount --bind /usr/lib/plymouth/label-freetype.so /usr/lib/plymouth/label-pango.so

mode=boot
case $what in shutdown | reboot) mode=$what ;; esac
plymouthd --no-daemon --no-boot-log --mode="$mode" --kernel-command-line="quiet splash" \
    ${PREVIEW_DEBUG:+--debug --debug-file="$PREVIEW_DEBUG"} &
for _ in {1..30}; do plymouth --ping && break; sleep 0.1; done
plymouth show-splash
for unit in systemd-udevd systemd-modules-load dev-disk-luks cryptsetup sysroot.mount initrd-switch-root; do
    plymouth update --status="$unit"
done
# Every password is wrong here, so you can see that too
[ "$what" = password ] && plymouth ask-for-password --number-of-tries=5 --command=false \
    --prompt='Please enter passphrase for disk Example SSD (luks-root):' >/dev/null 2>&1 &
sleep "$seconds"
plymouth quit 2>/dev/null
wait
