import QtQuick
import qs.config

// A meter made of cells, like the health and RAM bars.
Item {
    id: root

    property real value: 0
    property int cells: 20
    property real gap: 2
    property color on: Theme.cyan
    property color off: Theme.redDim

    readonly property int lit: value <= 0 ? 0 : Math.max(1, Math.round(Math.min(1, value) * cells))

    Repeater {
        model: root.cells
        Rectangle {
            required property int index
            readonly property real step: (root.width + root.gap) / root.cells
            // Snap both edges to whole pixels so every cell stays crisp
            x: Math.round(index * step)
            width: Math.max(1, Math.round((index + 1) * step) - x - root.gap)
            height: root.height
            color: index < root.lit ? root.on : root.off
        }
    }
}
