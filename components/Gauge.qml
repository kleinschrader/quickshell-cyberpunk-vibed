import QtQuick
import QtQuick.Layouts
import qs.config

// Label, cell bar and reading.
RowLayout {
    id: meter
    property string label
    property real value
    property string reading
    property bool hot: value >= 0.9
    property bool big: false
    property int readingWidth: big ? 108 : 84
    readonly property int textSize: (meter.big ? 20 : 16)
    Layout.fillWidth: true
    spacing: 12

    Label {
        Layout.preferredWidth: meter.big ? 108 : 76
        text: meter.label
        color: Theme.red
        font.weight: Font.DemiBold
        font.pixelSize: meter.textSize
    }
    SegBar {
        Layout.fillWidth: true
        implicitHeight: meter.big ? 16 : 8
        cells: 25
        value: meter.value
        on: meter.hot ? Theme.yellow : Theme.red
    }
    Label {
        Layout.preferredWidth: meter.readingWidth
        horizontalAlignment: Text.AlignRight
        text: meter.reading
        color: meter.hot ? Theme.yellow : Theme.cyan
        font.weight: Font.DemiBold
        font.pixelSize: meter.textSize
    }
}
