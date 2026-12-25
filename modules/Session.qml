pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.flavor
import qs.services

// Power menu. Actions work like quickhacks: hold to upload, let go to abort.
Overlay {
    id: root

    property int current: 0
    property int holding: -1
    property bool done: false

    readonly property var actions: [
        { name: "Lock",      hint: "back in five", time: 400, run: () => Quickshell.execDetached([Quickshell.shellPath("lock.sh")]) },
        { name: "Log out",   hint: "closes everything", time: 900, run: () => Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"]) },
        { name: "Suspend",   hint: "brb",  time: 400,  run: () => Quickshell.execDetached(["systemctl", "suspend"]) },
        { name: "Hibernate", hint: "see you tomorrow", hidden: !Sys.canHibernate, time: 900, run: () => Quickshell.execDetached(["systemctl", "hibernate"]) },
        { name: "Reboot",    hint: "off and on again",     time: 1200, run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { name: "Shut down", hint: "go touch grass",   time: 1200, run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
    ].filter(a => !a.hidden)

    function finish(index: int): void {
        if (done) return;
        done = true;
        Ui.close();
        actions[index].run();
    }

    Plate {
        anchors.centerIn: parent
        width: 460
        height: content.implicitHeight + 48
        br: 26

        NumberAnimation on opacity { from: 0; to: 1; duration: Theme.fast }

        MouseArea { anchors.fill: parent }

        Column {
            id: content
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 24 }
            spacing: 8
            focus: true

            Keys.onPressed: e => {
                const n = root.actions.length;
                if (e.key === Qt.Key_Down || e.key === Qt.Key_J || e.key === Qt.Key_Tab) {
                    root.holding = -1;
                    root.current = (root.current + 1) % n;
                } else if (e.key === Qt.Key_Up || e.key === Qt.Key_K || e.key === Qt.Key_Backtab) {
                    root.holding = -1;
                    root.current = (root.current + n - 1) % n;
                } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                    if (!e.isAutoRepeat) root.holding = root.current;
                } else return;
                e.accepted = true;
            }
            Keys.onReleased: e => {
                if (!e.isAutoRepeat && [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(e.key))
                    root.holding = -1;
            }

            GlitchLabel {
                text: "JACK OUT"
                Hazard { x: content.width - width; anchors.verticalCenter: parent.verticalCenter; width: 180 }
            }

            Repeater {
                model: root.actions

                Plate {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool active: root.current === index
                    readonly property bool uploading: root.holding === index
                    property real progress: 0

                    width: content.width
                    height: 60
                    br: 12
                    fill: active ? Theme.cyanDim : Theme.bgRaised
                    stroke: active ? Theme.cyan : Theme.redDim

                    // Fills over `time`, and snaps back when released
                    onUploadingChanged: {
                        if (uploading) {
                            upload.restart();
                        } else {
                            upload.stop();
                            progress = 0;
                        }
                    }
                    NumberAnimation {
                        id: upload
                        target: row
                        property: "progress"
                        from: 0
                        to: 1
                        duration: row.modelData.time
                        onFinished: root.finish(row.index)
                    }

                    Label {
                        id: name
                        anchors { left: parent.left; leftMargin: 16; top: parent.top; topMargin: 7 }
                        text: row.modelData.name
                        font.pixelSize: 21
                        font.weight: Font.Bold
                        color: row.active ? Theme.cyan : Theme.red
                    }
                    Label {
                        anchors { left: name.left; top: name.bottom; topMargin: -3 }
                        text: row.modelData.hint
                        visible: !row.uploading
                        color: Theme.text
                    }
                    SegBar {
                        anchors { left: name.left; right: parent.right; rightMargin: 24; bottom: parent.bottom; bottomMargin: 12 }
                        height: 8
                        cells: 40
                        value: row.progress
                        off: Theme.ink
                        visible: row.uploading
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: if (!pressed) root.current = row.index
                        onPressed: { root.current = row.index; root.holding = row.index; }
                        onReleased: root.holding = -1
                        onCanceled: root.holding = -1
                    }
                }
            }

            Label {
                text: "hold to confirm, esc to bail"
                topPadding: 6
                color: Theme.redMid
            }
        }
    }
}
