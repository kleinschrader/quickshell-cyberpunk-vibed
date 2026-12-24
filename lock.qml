import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.lock

// Lock screen. Runs as its own process (see lock.sh) so that nothing that
// happens to the main shell can affect it.
ShellRoot {
    Component.onCompleted: Quickshell.watchFiles = false

    LockContext {
        id: lockContext
        // The compositor keeps the screen locked unless told to unlock first
        onUnlocked: {
            session.locked = false;
            Qt.quit();
        }
    }

    WlSessionLock {
        id: session
        locked: true

        WlSessionLockSurface {
            color: "black"
            LockView {
                anchors.fill: parent
                context: lockContext
            }
        }
    }
}
