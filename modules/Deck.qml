pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.flavor
import qs.sections
import qs.services

// Control panel: sliders, Wi-Fi, Bluetooth, system load, media and the notification log.
Overlay {
    id: root
    dim: false

    component Rule: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.redDim
    }

    Plate {
        id: panel
        anchors { top: parent.top; right: parent.right; bottom: parent.bottom; topMargin: Theme.barDrop + 10; rightMargin: 20; bottomMargin: 20 }
        width: 420
        bl: 26
        br: 0

        transform: Translate { id: slide }
        NumberAnimation {
            target: slide
            property: "x"
            running: true
            from: Theme.motion ? 50 : 0
            to: 0
            duration: Theme.normal
            easing.type: Easing.OutCubic
        }
        NumberAnimation on opacity { from: 0; to: 1; duration: Theme.fast }

        MouseArea { anchors.fill: parent }

        Rail { anchors { left: parent.left; leftMargin: 8; top: parent.top; topMargin: 70; bottom: parent.bottom; bottomMargin: 70 } }
        EdgeTab { flip: true; x: -width; y: parent.height * 0.55; height: 180 }

        ColumnLayout {
            anchors { fill: parent; margins: 24; bottomMargin: 26 }
            spacing: 14

            RowLayout {
                Layout.fillWidth: true

                SystemClock { id: time; precision: SystemClock.Minutes }

                GlitchLabel {
                    Layout.fillWidth: true
                    text: Qt.formatDateTime(time.date, "ddd d MMMM")
                }
                HudButton {
                    text: "Mixer"
                    onClicked: Ui.open = "mixer"
                }
                HudButton {
                    text: "Power"
                    onClicked: Ui.open = "session"
                }
            }

            Sliders { Layout.fillWidth: true }
            Rule {}
            Load { Layout.fillWidth: true }
            Rule {}
            Wifi { id: wifi; Layout.fillWidth: true }
            Rule { visible: wifi.visible }
            Blues { id: blues; Layout.fillWidth: true }
            Rule { visible: blues.visible }
            Media { id: media; Layout.fillWidth: true }
            Rule { visible: media.visible }
            Messages { Layout.fillWidth: true; Layout.fillHeight: true }
            RowLayout {
                Layout.leftMargin: 12
                visible: Theme.showFlavor
                spacing: 12
                Barcode { code: Sys.host + Sys.kernel; implicitHeight: 24 }
                ColumnLayout {
                    spacing: 0
                    Micro { text: Sys.kernel }
                    Micro { text: "up " + Sys.duration(Sys.uptime) }
                }
            }
        }
    }
}
