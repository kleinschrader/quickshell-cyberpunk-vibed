import QtQuick
import qs.config

// A heading that splits into cyan and red for a moment when it appears.
Label {
    id: root

    property real split: 0

    font.pixelSize: 26
    font.weight: Font.Bold
    color: Theme.red

    Label {
        z: -1
        x: -root.split
        text: root.text
        font: root.font
        color: Theme.cyan
        opacity: 0.8
        visible: root.split !== 0
    }
    Label {
        z: -1
        x: root.split
        y: 1
        text: root.text
        font: root.font
        color: Theme.yellow
        opacity: 0.6
        visible: root.split !== 0
    }

    SequentialAnimation {
        running: Theme.motion
        PropertyAction { target: root; property: "split"; value: 7 }
        PauseAnimation { duration: 50 }
        PropertyAction { target: root; property: "split"; value: -4 }
        PauseAnimation { duration: 50 }
        PropertyAction { target: root; property: "split"; value: 2 }
        PauseAnimation { duration: 60 }
        PropertyAction { target: root; property: "split"; value: 0 }
    }
}
