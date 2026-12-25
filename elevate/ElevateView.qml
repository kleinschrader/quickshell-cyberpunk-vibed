pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.flavor

// What the "run as admin" window looks like (see modules/Elevate.qml). It only
// shows things and hands over what was typed.
Item {
    id: root

    property string message        // what is being asked
    property string icon
    property string details       // small print
    property string notice        // anything the system wants to say, e.g. a lockout
    property bool failed: false   // the last password was wrong
    property bool busy: false     // checking the password
    property bool plain: false    // show what is typed, for one-time codes

    signal allowed(password: string)
    signal denied()

    readonly property int slots: 16
    readonly property var codes: ["1C", "55", "7A", "BD", "E9", "FF"]
    property var typed: []

    function submit(): void {
        if (busy || input.text === "") return;
        const password = input.text;
        input.text = "";
        allowed(password);
    }

    onFailedChanged: if (failed) shake.restart()

    // Whatever was being typed when this popped up belongs somewhere else
    property bool ready: false
    Timer { running: true; interval: 350; onTriggered: root.ready = true }

    Rectangle { anchors.fill: parent; color: "#d9070305" }
    MouseArea {
        anchors.fill: parent
        onClicked: input.forceActiveFocus()
    }

    TextInput {
        id: input
        focus: true
        opacity: 0
        echoMode: TextInput.NoEcho
        readOnly: root.busy || !root.ready
        maximumLength: 256
        onTextChanged: {
            const next = root.typed.slice(0, text.length);
            while (next.length < text.length) next.push(root.codes[Math.floor(Math.random() * root.codes.length)]);
            root.typed = next;
        }
        onAccepted: if (root.ready) root.submit()
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: root.denied()
    }

    Plate {
        id: panel
        anchors.centerIn: parent
        width: 640
        height: 48 + body.implicitHeight + 52
        br: 26
        stroke: Theme.yellow

        transform: Translate { id: offset }
        SequentialAnimation {
            id: shake
            loops: 2
            NumberAnimation { target: offset; property: "x"; to: 10; duration: Theme.motion ? 35 : 0 }
            NumberAnimation { target: offset; property: "x"; to: -10; duration: Theme.motion ? 70 : 0 }
            NumberAnimation { target: offset; property: "x"; to: 0; duration: Theme.motion ? 35 : 0 }
        }

        Rectangle {
            width: parent.width
            height: 48
            color: Theme.yellow

            Label {
                anchors { left: parent.left; leftMargin: 32; verticalCenter: parent.verticalCenter }
                text: "ROOT ACCESS"
                color: Theme.ink
                font.pixelSize: 24
                font.weight: Font.Bold
            }
            Hazard {
                anchors { right: parent.right; rightMargin: 28; verticalCenter: parent.verticalCenter }
                width: 200
                height: 16
                tint: Theme.ink
            }
        }
        EdgeTab { x: parent.width; y: 80; height: 90 }

        ColumnLayout {
            id: body
            anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 72; leftMargin: 32; rightMargin: 32 }
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 16
                AppIcon {
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 44
                    Layout.alignment: Qt.AlignTop
                    icon: root.icon
                    name: "!"
                    tint: Theme.yellow
                }
                Label {
                    Layout.fillWidth: true
                    text: root.message
                    font.pixelSize: 19
                    wrapMode: Text.Wrap
                    maximumLineCount: 5
                }
            }

            Row {
                spacing: 5
                Repeater {
                    model: root.slots
                    Plate {
                        id: slot
                        required property int index
                        // Long passwords scroll, so the newest one stays visible
                        readonly property int at: index + Math.max(0, root.typed.length - root.slots)
                        readonly property string code: root.typed[at] ?? ""
                        width: 31
                        height: 38
                        br: 7
                        fill: code ? Theme.cyanDim : Theme.bgRaised
                        stroke: code || at === root.typed.length ? Theme.cyan : Theme.redDim
                        Label {
                            anchors.centerIn: parent
                            text: root.plain ? input.text.charAt(slot.at) : slot.code
                            color: Theme.cyan
                            font.weight: Font.Bold
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Label {
                    Layout.fillWidth: true
                    text: root.busy ? "hang on" : root.notice || (root.failed ? "nope, try again" : "your password, if you're sure")
                    color: root.failed || root.notice ? Theme.yellow : Theme.redMid
                    font.pixelSize: 18
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                }
                HudButton {
                    implicitWidth: 100
                    implicitHeight: 36
                    text: "Deny"
                    onClicked: root.denied()
                }
                HudButton {
                    implicitWidth: 100
                    implicitHeight: 36
                    text: "Allow"
                    active: enabled
                    enabled: input.text !== "" && !root.busy
                    onClicked: root.submit()
                }
            }

            Micro {
                Layout.fillWidth: true
                text: root.details
            }
        }
    }
}
