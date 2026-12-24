pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The notification daemon. `popups` are on screen now, `history` is the log.
Singleton {
    id: root

    property bool silenced: false
    property var popups: []
    readonly property var history: [...server.trackedNotifications.values].reverse()

    function hide(n: var): void {
        popups = popups.filter(p => p !== n);
        if (n?.transient) n.expire();
    }

    function clear(): void {
        popups = [];
        for (const n of [...server.trackedNotifications.values]) n.dismiss();
    }

    function timeout(n: var): int {
        if (n.urgency === NotificationUrgency.Critical) return 0; // stays until dismissed
        return n.expireTimeout > 0 ? n.expireTimeout : 6000;
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.popups = root.popups.filter(p => p !== n));
            if (!root.silenced || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups].slice(0, 5);
        }
    }
}
