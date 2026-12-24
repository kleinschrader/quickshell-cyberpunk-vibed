import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Brief volume and brightness readout. Never takes input.
PanelWindow {
    id: root

    property string kind: "volume"
    property bool shown: false
    property bool armed: false   // ignore the values that arrive during startup

    readonly property bool muted: kind === "volume" && Audio.muted
    readonly property real value: kind === "volume" ? Audio.volume : Sys.brightness

    function flash(what: string): void {
        if (!armed || Ui.open === "deck") return;
        kind = what;
        shown = true;
        hide.restart();
    }

    screen: Ui.screen
    visible: shown || plate.opacity > 0
    color: "transparent"
    implicitWidth: 380
    implicitHeight: 64
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 90
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "netrunner-osd"

    Timer { interval: 1500; running: true; onTriggered: root.armed = true }

    Timer { id: hide; interval: 1400; onTriggered: root.shown = false }

    Connections {
        target: Audio
        function onVolumeChanged() { root.flash("volume"); }
        function onMutedChanged() { root.flash("volume"); }
    }
    // Brightness also changes by itself, e.g. when idle, so the popup is not
    // tied to the value. The brightness keys in hyprland.lua ask for it.
    IpcHandler {
        target: "osd"
        function brightness(): void { root.flash("brightness"); }
    }

    Plate {
        id: plate
        anchors.fill: parent
        br: 16
        opacity: root.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }

        Label {
            anchors { left: parent.left; leftMargin: 20; top: parent.top; topMargin: 9 }
            text: root.kind === "volume" ? "Volume" : "Brightness"
            font.pixelSize: 18
            font.weight: Font.DemiBold
            color: Theme.red
        }
        Label {
            anchors { right: parent.right; rightMargin: 20; top: parent.top; topMargin: 5 }
            text: root.muted ? "Mute" : Math.round(root.value * 100)
            font.pixelSize: 24
            font.weight: Font.Bold
            color: root.muted ? Theme.redMid : Theme.cyan
        }
        SegBar {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 20; rightMargin: 20; bottomMargin: 14 }
            height: 10
            cells: 40
            value: root.value
            on: root.muted ? Theme.redMid : Theme.cyan
        }
    }
}
