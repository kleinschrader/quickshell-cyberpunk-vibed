#!/bin/bash
# Install the boot theme and rebuild the boot image (Arch, mkinitcpio).
# Usage: sudo plymouth/install.sh
set -u
here=$(dirname "$(readlink -f "$0")")
themes=/usr/share/plymouth/themes
die() { echo "$*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "Needs root: sudo $0"
command -v plymouth-set-default-theme >/dev/null || die "Plymouth isn't installed."
command -v mkinitcpio >/dev/null || die "This only knows mkinitcpio. Copy the theme and rebuild by hand."
grep -qE '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf || die "Add 'plymouth' to HOOKS in /etc/mkinitcpio.conf first."
grep -qw splash /proc/cmdline || echo "Note: 'splash' isn't on the kernel command line, so the theme won't show."

old=$(plymouth-set-default-theme)

# Keep a copy of every boot file that is about to be replaced
backup=/var/lib/netrunner-boot-backup
mapfile -t files < <(sed -nE "s/^[a-z]+_(image|uki)=[\"']?([^\"']+)[\"']?.*/\2/p" /etc/mkinitcpio.d/*.preset | sort -u)
ukis=()
rm -rf "$backup"; mkdir -m 700 "$backup"
for f in "${files[@]}"; do
    [ -f "$f" ] || continue
    [[ $f == *.efi ]] && ukis+=("$f")
    free=$(df --output=avail -m "$(dirname "$f")" | tail -1)
    [ "$free" -ge 10 ] || die "Only ${free} MB free next to $f. Nothing was changed."
    mkdir -p "$backup$(dirname "$f")" && cp "$f" "$backup$f" || die "Could not back up $f. Nothing was changed."
done

undo() {
    echo; echo "$1" >&2
    local ok=1
    for f in "${files[@]}"; do
        [ -f "$backup$f" ] || continue
        cp "$backup$f" "$f" && cmp -s "$backup$f" "$f" || ok=0
    done
    plymouth-set-default-theme "$old" || ok=0
    sync
    [ $ok = 1 ] && die "Put the old boot files back. You can reboot as usual."
    die "COULD NOT PUT EVERYTHING BACK. Don't reboot yet. Copies are in $backup"
}

rm -rf "$themes/netrunner"
cp -r "$here/netrunner" "$themes/" && chown -R root:root "$themes/netrunner" && chmod -R u=rwX,go=rX "$themes/netrunner" \
    && plymouth-set-default-theme netrunner || undo "Could not install the theme."
mkinitcpio -P || undo "Building the boot image failed."

# With Secure Boot on, an unsigned image would not start
if bootctl status 2>/dev/null | grep -q 'Secure Boot: enabled' && command -v sbctl >/dev/null; then
    for f in "${ukis[@]}"; do
        sbctl verify "$f" 2>&1 | grep -q 'is signed' || undo "$f isn't signed."
        echo "$f is signed"
    done
fi
sync

echo
echo "Done. You'll see it on the next boot."
[ "$old" = netrunner ] || echo "To go back: sudo plymouth-set-default-theme $old && sudo mkinitcpio -P"
