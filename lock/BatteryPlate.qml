import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.flavor
import qs.services

// Battery panel on the lock screen.
Plate {
    id: root

    readonly property var battery: Sys.battery
    readonly property real seconds: (Sys.charging ? battery?.timeToFull : battery?.timeToEmpty) ?? 0
    readonly property real watts: Math.abs(battery?.changeRate ?? 0)

    // The combined "display" battery has no model or health, the real one does
    readonly property var cell: Sys.batteryCell

    implicitHeight: body.implicitHeight + 44
    br: 26

    Rail { anchors { left: parent.left; leftMargin: 9; top: parent.top; topMargin: 22; bottom: parent.bottom; bottomMargin: 22 } }
    EdgeTab { x: parent.width; y: 24; height: 64 }

    ColumnLayout {
        id: body
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 28; rightMargin: 28 }
        spacing: 2

        Gauge {
            big: true
            readingWidth: 52   // just enough for "100%"
            label: Sys.charging ? "Charging" : "Battery"
            value: Sys.charge
            reading: Math.round(Sys.charge * 100) + "%"
            hot: !Sys.charging && Sys.charge <= 0.2
        }
        Callout {
            id: info
            big: true
            visible: root.seconds > 0 || root.watts >= 0.1
            Readout {
                visible: root.seconds > 0
                label: Sys.charging ? "Full in" : "Left"
                value: Sys.duration(root.seconds)
                textSize: info.textSize
            }
            Readout {
                visible: root.watts >= 0.1
                label: "Power"
                value: root.watts.toFixed(1) + " W"
                textSize: info.textSize
            }
        }
        RowLayout {
            Layout.topMargin: 12
            visible: Theme.showFlavor && root.cell !== null
            spacing: 12
            Barcode { code: root.cell?.model ?? ""; implicitWidth: 108; implicitHeight: 27 }
            ColumnLayout {
                spacing: 0
                Micro { text: root.cell?.model ?? "" }
                Micro {
                    text: [
                        root.cell ? `${root.cell.energy.toFixed(1)} / ${root.cell.energyCapacity.toFixed(1)} Wh` : "",
                        root.cell?.healthSupported ? `health ${Math.round(root.cell.healthPercentage)}%` : ""
                    ].filter(s => s).join("  //  ")
                }
            }
        }
    }
}
