import QtQuick
import qs.config

Plate {
    id: root

    property string text
    property bool active: false
    signal clicked()

    readonly property bool hot: area.containsMouse

    implicitWidth: label.implicitWidth + 28
    implicitHeight: 30
    br: 8
    opacity: enabled ? 1 : 0.35
    fill: active ? Theme.cyan : hot ? Theme.redDim : "transparent"
    stroke: active ? Theme.cyan : hot ? Theme.red : Theme.redMid

    Label {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, root.width - 16)
        text: root.text
        font.weight: Font.DemiBold
        color: root.active ? Theme.ink : root.hot ? Theme.text : Theme.red
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
