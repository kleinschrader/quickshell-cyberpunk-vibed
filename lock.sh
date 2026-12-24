#!/bin/sh
# Start the lock screen. If it crashes, Hyprland stays locked, so start it
# again to take over (needs misc:allow_session_lock_restore).
dir=$(dirname "$(readlink -f "$0")")

# The lid, the idle timer and a keypress can all ask at once. One is enough.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/netrunner-lock"
flock -n 9 || exit 0

for _ in 1 2 3 4 5; do
    qs -n -p "$dir/lock.qml"
    case $? in
        0) exit 0 ;;            # unlocked
        130 | 143) exit 1 ;;    # stopped on purpose, so stay out of the way
    esac
    sleep 0.5
done
exit 1
