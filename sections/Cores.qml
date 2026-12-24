pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

// One slot per physical core, with a bar for each of its threads.
// More than eight cores wrap into even rows.
GridLayout {
    id: root

    readonly property int cells: 10
    readonly property int count: Sys.coreThreads.length

    columns: Math.max(1, Math.ceil(count / Math.ceil(count / 8)))
    columnSpacing: 10
    rowSpacing: 12
    uniformCellWidths: true

    Repeater {
        model: Sys.coreThreads

        ColumnLayout {
            id: core
            required property var modelData   // thread numbers, e.g. [0, 1]
            required property int index
            readonly property real peak: Math.max(...modelData.map(t => Sys.threadLoad[t] ?? 0))

            Layout.fillWidth: true
            spacing: 4

            Row {
                id: bars
                Layout.fillWidth: true
                spacing: 3

                Repeater {
                    model: core.modelData

                    Column {
                        id: bar
                        required property int modelData
                        readonly property real load: Sys.threadLoad[modelData] ?? 0
                        readonly property int lit: load <= 0 ? 0 : Math.max(1, Math.round(load * root.cells))

                        width: (bars.width - bars.spacing * (core.modelData.length - 1)) / core.modelData.length
                        spacing: 2

                        Repeater {
                            model: root.cells
                            Rectangle {
                                required property int index
                                width: bar.width
                                height: 5
                                color: root.cells - index > bar.lit ? Theme.redDim
                                    : bar.load >= 0.9 ? Theme.yellow : Theme.red
                            }
                        }
                    }
                }
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                text: core.index + 1
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: core.peak >= 0.9 ? Theme.yellow : Theme.redMid
            }
        }
    }
}
