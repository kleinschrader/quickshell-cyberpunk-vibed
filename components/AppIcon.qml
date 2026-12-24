import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.config

// Themed app icon, or the app's initial when the icon theme has none.
Item {
    id: root

    property string icon
    property string name
    property color tint: Theme.red
    readonly property string source: !icon ? "" : icon.startsWith("/") ? "file://" + icon
        : icon.includes("://") ? icon : Quickshell.iconPath(icon, true)

    implicitWidth: 28
    implicitHeight: 28

    IconImage {
        anchors.fill: parent
        source: root.source
        visible: root.source !== ""
    }

    Plate {
        anchors.fill: parent
        visible: root.source === ""
        fill: "transparent"
        stroke: root.tint
        br: 7

        Label {
            anchors.centerIn: parent
            text: root.name.charAt(0).toUpperCase()
            color: root.tint
            font.weight: Font.Bold
        }
    }
}
