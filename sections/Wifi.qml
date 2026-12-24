pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

// Wi-Fi switch and network list.
ColumnLayout {
    id: wifi
    property bool expanded: false
    property bool collapsible: true
    property int rows: 6
    property bool big: false
    property var asking: null    // network waiting for a password

    spacing: big ? 8 : 6
    visible: Net.wifi !== null

    // Scanning costs power, so only do it while asked to
    property bool scan: expanded
    property bool counted: false
    function count(on: bool): void {
        if (on === counted) return;
        counted = on;
        Net.scanners += on ? 1 : -1;
    }
    onScanChanged: count(scan)
    Component.onCompleted: count(scan)
    Component.onDestruction: count(false)

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Label {
            text: "Wi-Fi"
            color: Theme.red
            font.weight: Font.DemiBold
            Layout.preferredWidth: wifi.big ? 72 : 56
            font.pixelSize: wifi.big ? 26 : 16
        }
        Label {
            Layout.fillWidth: true
            text: !Net.wifiEnabled ? "Off" : Net.active?.name ?? "Not connected"
            font.pixelSize: wifi.big ? 20 : 16
            color: Theme.cyan
            font.weight: Font.DemiBold
        }
        HudButton {
            text: "Networks"
            visible: Net.wifiEnabled && wifi.collapsible
            active: wifi.expanded
            onClicked: { wifi.expanded = !wifi.expanded; wifi.asking = null; }
        }
        HudButton {
            text: Net.wifiEnabled ? "On" : "Off"
            active: Net.wifiEnabled
            onClicked: Net.setWifi(!Net.wifiEnabled)
        }
    }

    Repeater {
        model: ScriptModel { values: wifi.expanded && Net.wifiEnabled ? Net.networks.slice(0, wifi.rows) : [] }

        ColumnLayout {
            id: entry
            required property var modelData
            readonly property bool asking: wifi.asking === modelData
            Layout.fillWidth: true
            spacing: 4

            Plate {
                Layout.fillWidth: true
                implicitHeight: wifi.big ? 44 : 32
                br: 8
                fill: entryArea.containsMouse ? Theme.redDim : Theme.bgRaised
                stroke: entry.modelData.connected ? Theme.cyan : Theme.redDim

                Label {
                    anchors { left: parent.left; leftMargin: 12; right: status.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    text: entry.modelData.name
                    font.pixelSize: wifi.big ? 19 : 16
                    color: entry.modelData.connected ? Theme.cyan : Theme.text
                }
                Label {
                    id: status
                    anchors { right: strength.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    text: entry.modelData.stateChanging ? "Working" : entry.modelData.connected ? "Connected"
                        : entry.modelData.known ? "Saved" : Net.isOpen(entry.modelData) ? "Open" : ""
                    color: Theme.red
                }
                SegBar {
                    id: strength
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    width: 30
                    height: 8
                    cells: 4
                    value: entry.modelData.signalStrength
                }
                MouseArea {
                    id: entryArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const n = entry.modelData;
                        if (n.connected) n.disconnect();
                        else if (n.known || Net.isOpen(n)) n.connect();
                        else if (Net.takesPassword(n)) wifi.asking = entry.asking ? null : n;
                        else Quickshell.execDetached([...Theme.terminal, "nmtui", "connect"]);
                    }
                }
            }

            Plate {
                Layout.fillWidth: true
                implicitHeight: 34
                visible: entry.asking
                br: 8
                stroke: Theme.cyan

                Label {
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    visible: psk.text === ""
                    text: "what's the password?"
                    color: Theme.redMid
                }
                TextInput {
                    id: psk
                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    clip: true
                    color: Theme.cyan
                    font.family: Theme.font
                    font.pixelSize: 17
                    onVisibleChanged: if (visible) forceActiveFocus(); else text = ""
                    onAccepted: {
                        if (text.length < 8) return;
                        entry.modelData.connectWithPsk(text);
                        wifi.asking = null;
                    }
                }
            }
        }
    }
}
