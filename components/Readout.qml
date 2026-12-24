import QtQuick
import qs.config

// Small "label value" pair for details that do not need their own bar.
Row {
    id: root

    property string label
    property string value
    property bool hot: false
    property int textSize: 15

    spacing: 6

    Label {
        text: root.label
        color: Theme.redMid
        font.pixelSize: root.textSize
    }
    Label {
        text: root.value
        color: root.hot ? Theme.yellow : Theme.cyan
        font.pixelSize: root.textSize
        font.weight: Font.DemiBold
    }
}
