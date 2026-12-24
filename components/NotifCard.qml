pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Notifications
import qs.config

// One notification. Used by both the popups and the log.
Plate {
    id: root

    required property var notif
    readonly property bool critical: notif?.urgency === NotificationUrgency.Critical
    readonly property bool hovered: hover.hovered

    implicitHeight: body.implicitHeight + 24
    br: 14
    stroke: critical ? Theme.yellow : Theme.redMid

    HoverHandler { id: hover }

    // Left click runs the default action, any other click just dismisses
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => {
            const n = root.notif;
            const main = [...n.actions].find(a => a.identifier === "default");
            if (e.button === Qt.LeftButton && main) main.invoke();
            else n.dismiss();
        }
    }

    AppIcon {
        id: icon
        anchors { left: parent.left; top: parent.top; margins: 14 }
        width: 36
        height: 36
        icon: root.notif?.image || root.notif?.appIcon || ""
        name: root.notif?.appName || "?"
        tint: root.critical ? Theme.yellow : Theme.red
    }

    Column {
        id: body
        anchors { left: icon.right; leftMargin: 12; right: parent.right; rightMargin: 16; top: parent.top; topMargin: 11 }
        spacing: 1

        Label {
            width: parent.width
            text: root.notif?.appName || "Notification"
            font.pixelSize: 14
            font.weight: Font.DemiBold
            color: root.critical ? Theme.yellow : Theme.red
        }
        Label {
            width: parent.width
            text: root.notif?.summary ?? ""
            font.pixelSize: 19
            font.weight: Font.Bold
            color: Theme.cyan
            wrapMode: Text.Wrap
            maximumLineCount: 2
        }
        Label {
            width: parent.width
            visible: text !== ""
            text: root.notif?.body ?? ""
            wrapMode: Text.Wrap
            maximumLineCount: 4
        }

        Flow {
            width: parent.width
            topPadding: 8
            spacing: 8
            visible: buttons.count > 0

            Repeater {
                id: buttons
                model: [...(root.notif?.actions ?? [])].filter(a => a.identifier !== "default")
                HudButton {
                    required property var modelData
                    text: modelData.text
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
