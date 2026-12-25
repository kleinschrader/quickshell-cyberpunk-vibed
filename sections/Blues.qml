pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.components
import qs.config
import qs.services

// Bluetooth switch and device list. Right click a paired device to forget it.
ColumnLayout {
    id: root
    property bool big: false
    property int rows: 4
    property var asking: null    // device that might be forgotten

    spacing: big ? 8 : 6
    visible: Blue.available

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Label {
            Layout.fillWidth: true
            text: "Bluetooth"
            color: Theme.red
            font.weight: Font.DemiBold
            font.pixelSize: root.big ? 26 : 16
        }
        HudButton {
            visible: Blue.on
            text: "Search"
            active: Blue.searching
            onClicked: Blue.search(!Blue.searching)
        }
        HudButton {
            text: Blue.on ? "On" : "Off"
            active: Blue.on
            onClicked: Blue.setOn(!Blue.on)
        }
    }

    // Half a row sticks out when there is more to scroll to
    ListView {
        id: list
        readonly property real step: (root.big ? 44 : 32) + spacing
        Layout.fillWidth: true
        implicitHeight: count > root.rows ? (root.rows + 0.5) * step : count * step - spacing
        visible: count > 0
        clip: true
        spacing: root.spacing
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Blue.on ? Blue.devices : [] }

        delegate: Plate {
            id: entry
            required property var modelData
            readonly property bool asking: root.asking === modelData
            readonly property var parts: modelData.connected ? Blue.parts(modelData) : []
            width: list.width
            implicitHeight: root.big ? 44 : 32
            br: 8
            fill: area.containsMouse ? Theme.redDim : Theme.bgRaised
            stroke: modelData.connected ? Theme.cyan : Theme.redDim

            Label {
                anchors { left: parent.left; leftMargin: 12; right: sides.visible ? sides.left : status.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                text: entry.modelData.name
                font.pixelSize: root.big ? 19 : 16
                color: entry.modelData.connected ? Theme.cyan : Theme.text
            }
            Label {
                id: status
                anchors { right: charge.left; rightMargin: charge.visible ? 12 : 0; verticalCenter: parent.verticalCenter }
                visible: !entry.asking && !sides.visible
                text: {
                    const d = entry.modelData;
                    if (d === Blue.joining) return "Pairing";
                    if (d === Blue.failed) return "didn't work";
                    if (d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting) return "Working";
                    if (d.connected) return d.batteryAvailable ? Math.round(d.battery * 100) + "%" : "Connected";
                    return d.paired ? "Saved" : "New";
                }
                color: entry.modelData === Blue.failed ? Theme.yellow : Theme.red
            }
            SegBar {
                id: charge
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                visible: !entry.asking && !sides.visible && entry.modelData.connected && entry.modelData.batteryAvailable
                width: visible ? 30 : 0
                height: 8
                cells: 4
                value: entry.modelData.battery
                on: value <= 0.2 ? Theme.yellow : Theme.cyan
            }
            // Earbuds: left, right and case, as far as they are known
            Row {
                id: sides
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                visible: !entry.asking && entry.parts.length > 0
                spacing: 12
                Repeater {
                    model: entry.parts
                    Row {
                        id: side
                        required property var modelData
                        spacing: 5
                        Label { text: side.modelData.name; color: Theme.red }
                        Label {
                            text: side.modelData.level + "%"
                            color: side.modelData.level <= 20 ? Theme.yellow : Theme.cyan
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: e => {
                    if (e.button === Qt.RightButton) root.asking = entry.asking || !entry.modelData.paired ? null : entry.modelData;
                    else if (entry.asking) root.asking = null;
                    else Blue.use(entry.modelData);
                }
            }
            HudButton {
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                visible: entry.asking
                implicitHeight: 24
                text: "Forget"
                onClicked: {
                    root.asking = null;
                    entry.modelData.forget();
                }
            }
        }
    }

    Label {
        visible: Blue.on && Blue.devices.length === 0
        text: Blue.searching ? "looking around..." : "nothing paired yet"
        color: Theme.redMid
    }
}
