pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

// Notification log.
ColumnLayout {
    id: root
    property bool big: false
    spacing: 14

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Label {
            Layout.fillWidth: true
            text: "Messages"
            color: Theme.red
            font.pixelSize: root.big ? 26 : 20
            font.weight: Font.Bold
        }
        HudButton {
            text: "Silence"
            active: Notifs.silenced
            onClicked: Notifs.silenced = !Notifs.silenced
        }
        HudButton {
            text: "Clear"
            enabled: Notifs.history.length > 0
            onClicked: Notifs.clear()
        }
    }

    ListView {
        id: log
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: Math.max(24, contentHeight)
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Notifs.history }
        delegate: NotifCard {
            required property var modelData
            notif: modelData
            width: log.width
            fill: Theme.bgRaised
        }

        Label {
            visible: log.count === 0
            text: Notifs.silenced ? "shh" : "all quiet"
            color: Theme.redMid
        }
    }
}
