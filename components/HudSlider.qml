import QtQuick
import qs.config

// Label and a draggable handle with the value. Click the label to mute.
Item {
    id: root

    property string label
    property real value: 0
    property bool muted: false
    property bool canMute: false
    property bool big: false
    readonly property string readout: muted ? "Mute" : String(Math.round(value * 100))
    property int labelWidth: big ? 120 : 88
    signal moved(real value)
    signal muteToggled()

    implicitHeight: big ? 44 : 30

    Label {
        id: name
        width: root.labelWidth - 8
        height: parent.height
        text: root.label
        color: nameArea.containsMouse && root.canMute ? Theme.cyan : Theme.red
        font.pixelSize: root.big ? 20 : 16
        font.weight: Font.DemiBold

        MouseArea {
            id: nameArea
            anchors.fill: parent
            enabled: root.canMute
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.muteToggled()
        }
    }

    // Like the game's settings: outlined box, solid handle, value in the middle
    Plate {
        id: track
        anchors { left: name.right; leftMargin: 8; right: parent.right; verticalCenter: parent.verticalCenter }
        height: Math.min(parent.height, root.big ? 36 : 26)
        br: 8
        stroke: area.containsMouse || area.pressed ? Theme.red : Theme.redDim

        Label {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            text: root.readout
            color: root.muted ? Theme.redMid : Theme.cyan
            font.pixelSize: root.big ? 20 : 16
            font.weight: Font.DemiBold
        }

        Plate {
            id: handle
            x: Math.round((track.width - width) * Math.max(0, Math.min(1, root.value)))
            width: root.big ? 38 : 28
            height: parent.height
            br: 8
            fill: root.muted ? Theme.redDim : Theme.red
            stroke: fill

            // The same value in dark, only visible where the handle covers it
            Item {
                anchors.fill: parent
                clip: true
                Label {
                    x: -handle.x
                    width: track.width
                    height: track.height
                    horizontalAlignment: Text.AlignHCenter
                    text: root.readout
                    color: root.muted ? Theme.red : Theme.ink
                    font.pixelSize: root.big ? 20 : 16
                    font.weight: Font.DemiBold
                }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            // Where on the handle it was grabbed, so it does not jump
            property real grab: 0
            function set(x: real): void { root.moved(Math.max(0, Math.min(1, (x - grab) / (width - handle.width)))); }
            onPressed: e => {
                const onHandle = e.x >= handle.x && e.x <= handle.x + handle.width;
                grab = onHandle ? e.x - handle.x : handle.width / 2;
                if (!onHandle) set(e.x);
            }
            onPositionChanged: e => { if (pressed) set(e.x); }
            onWheel: e => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }
}
