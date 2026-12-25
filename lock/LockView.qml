pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.config
import qs.flavor
import qs.services

// What the lock screen looks like. The password is a Breach Protocol buffer:
// every character typed drops a random code into the next slot.
// The greeter reuses it with its own context and title.
Item {
    id: root

    // A LockContext, or anything with the same members (see greet/GreetContext.qml)
    required property var context
    property string title: "LOCKED"
    property string subtitle: ""
    readonly property alias panel: panel

    readonly property int slots: 16
    readonly property var codes: ["1C", "55", "7A", "BD", "E9", "FF"]
    property var typed: []
    property bool caps: false

    function toggleReveal(): void {
        if (context.password !== "" && !context.checking) context.revealed = !context.revealed;
    }

    // Codes are random and unrelated to what was typed
    function sync(): void {
        const n = context.password.length;
        const next = typed.slice(0, n);
        while (next.length < n) next.push(codes[Math.floor(Math.random() * codes.length)]);
        typed = next;
    }

    Rectangle { anchors.fill: parent; color: Theme.ink }
    Image {
        anchors.fill: parent
        source: Theme.wallpaper
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle { anchors.fill: parent; color: Theme.scrim }

    TextInput {
        id: input
        focus: true
        opacity: 0
        echoMode: TextInput.NoEcho
        readOnly: root.context.checking
        maximumLength: 256
        onTextChanged: root.context.password = text
        onAccepted: root.context.submit()
        Component.onCompleted: forceActiveFocus()

        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) {
                input.text = "";
                e.accepted = true;
                return;
            }
            if (e.key === Qt.Key_Tab) {
                root.toggleReveal();
                e.accepted = true;
                return;
            }
            // Wayland does not report Caps Lock, but the letters give it away
            if (/^\p{L}$/u.test(e.text) && e.text.toLowerCase() !== e.text.toUpperCase())
                root.caps = (e.text === e.text.toUpperCase()) !== Boolean(e.modifiers & Qt.ShiftModifier);
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: input.forceActiveFocus()
    }

    Connections {
        target: root.context
        function onPasswordChanged() {
            if (input.text !== root.context.password) input.text = root.context.password;
            root.sync();
        }
        function onRejected() { shake.restart(); }
    }

    Plate {
        id: panel
        anchors.centerIn: parent
        width: buffer.width + 64
        height: 180
        br: 26
        stroke: root.context.failed ? Theme.yellow : Theme.redMid

        transform: Translate { id: offset }
        SequentialAnimation {
            id: shake
            loops: 2
            NumberAnimation { target: offset; property: "x"; to: 10; duration: Theme.motion ? 35 : 0 }
            NumberAnimation { target: offset; property: "x"; to: -10; duration: Theme.motion ? 70 : 0 }
            NumberAnimation { target: offset; property: "x"; to: 0; duration: Theme.motion ? 35 : 0 }
        }

        GlitchLabel {
            id: title
            anchors { left: parent.left; leftMargin: 32; top: parent.top; topMargin: 22 }
            text: root.title
        }
        Label {
            anchors { left: title.right; leftMargin: 14; baseline: title.baseline }
            visible: text !== ""
            text: root.subtitle
            font.pixelSize: 22
            font.weight: Font.DemiBold
            color: Theme.redMid
        }

        HudButton {
            anchors { right: buffer.right; verticalCenter: title.verticalCenter }
            text: root.context.revealed ? "Hide" : "Reveal"
            active: root.context.revealed
            enabled: root.context.password !== "" && !root.context.checking
            onClicked: root.toggleReveal()
        }

        Hazard {
            anchors { right: buffer.right; bottom: parent.bottom; bottomMargin: 26; rightMargin: 14 }
            width: 180
            tint: root.context.failed ? Theme.yellow : Theme.redDim
        }
        EdgeTab { x: parent.width; y: 30; height: 90 }
        EdgeTab { flip: true; x: -width; y: parent.height - 120; height: 90 }

        Row {
            id: buffer
            anchors { left: title.left; top: title.bottom; topMargin: 12 }
            spacing: 6

            Repeater {
                model: root.slots

                Plate {
                    id: slot
                    required property int index
                    // Long passwords scroll, so the newest code stays visible
                    readonly property int at: index + Math.max(0, root.typed.length - root.slots)
                    readonly property string code: root.typed[at] ?? ""
                    readonly property string shown: {
                        if (!code || !root.context.revealed) return code;
                        const c = root.context.password.charAt(at);
                        return c === " " ? "␣" : c;
                    }
                    readonly property bool next: at === root.typed.length

                    width: 40
                    height: 44
                    br: 8
                    fill: code ? Theme.cyanDim : Theme.bgRaised
                    stroke: code || next ? Theme.cyan : Theme.redDim

                    Label {
                        anchors.centerIn: parent
                        text: slot.shown
                        color: Theme.cyan
                        font.pixelSize: 20
                        font.weight: Font.Bold
                    }
                }
            }
        }

        Label {
            anchors { left: title.left; right: parent.right; rightMargin: 32; top: buffer.bottom; topMargin: 14 }
            font.pixelSize: 18
            color: root.context.failed || (root.caps && !root.context.checking) ? Theme.yellow : Theme.redMid
            text: root.context.checking ? "hang on"
                : root.context.failed ? root.context.notice || "nope, try again"
                : root.caps ? "caps lock is on"
                : "password, then enter"
        }
    }

    BatteryPlate {
        anchors { left: parent.left; bottom: parent.bottom; margins: 20 }
        width: 424
        visible: Sys.hasBattery
    }

    ClockPlate {
        anchors { right: parent.right; bottom: parent.bottom; margins: 20 }
        width: 480
    }
}
