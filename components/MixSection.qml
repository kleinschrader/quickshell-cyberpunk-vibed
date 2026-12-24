pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

// Titled group of mixer rows.
Column {
    id: root

    property string title
    property var nodes: []
    property string empty

    width: parent?.width ?? 0
    spacing: 10

    Label {
        text: root.title
        color: Theme.redMid
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }
    Repeater {
        model: ScriptModel { values: root.nodes }
        MixRow {
            required property PwNode modelData
            node: modelData
            width: root.width
        }
    }
    Label {
        visible: root.nodes.length === 0
        text: root.empty
        color: Theme.redMid
    }
}
