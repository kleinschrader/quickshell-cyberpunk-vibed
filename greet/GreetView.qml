pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import qs.components
import qs.config
import qs.lock

// The login screen: the lock screen, plus a picker for the session (and the
// person, if there is more than one) and buttons to reboot or power off.
Item {
    id: root

    required property GreetContext context
    required property Choices choices

    LockView {
        id: view
        anchors.fill: parent
        context: root.context
        title: "LOGIN"
        subtitle: root.context.user ? "// " + root.context.user : ""
    }

    Plate {
        // The panel fills the same area as this view, so its position carries over
        x: view.panel.x
        y: view.panel.y + view.panel.height + 16
        width: picker.width + 64
        height: picker.height + 40
        br: 14
        visible: root.choices.sessions.length > 1 || root.choices.users.length > 1

        Column {
            id: picker
            anchors { left: parent.left; leftMargin: 32; verticalCenter: parent.verticalCenter }
            spacing: 10

            PickRow {
                label: "Session"
                visible: root.choices.sessions.length > 1
                model: root.choices.sessions.map(s => s.name)
                current: root.choices.sessions.findIndex(s => s.command.join(" ") === root.context.command.join(" "))
                onPicked: i => root.context.command = root.choices.sessions[i].command
            }
            PickRow {
                label: "User"
                visible: root.choices.users.length > 1
                model: root.choices.users
                current: root.choices.users.indexOf(root.context.user)
                onPicked: i => root.context.user = root.choices.users[i]
            }
        }
    }

    Row {
        anchors { right: parent.right; top: parent.top; margins: 20 }
        spacing: 10
        HudButton { text: "Reboot"; onClicked: power.run("reboot") }
        HudButton { text: "Power off"; onClicked: power.run("poweroff") }
    }

    Process {
        id: power
        function run(action: string): void {
            command = ["systemctl", action];
            running = true;
        }
    }

    component PickRow: Row {
        id: row
        property string label
        property var model: []
        property int current: -1
        signal picked(int index)

        spacing: 6

        Label {
            width: 90
            height: 30
            text: row.label
            color: Theme.redMid
            font.weight: Font.DemiBold
        }
        Repeater {
            model: row.model
            HudButton {
                required property int index
                required property string modelData
                text: modelData
                active: index === row.current
                enabled: !root.context.checking
                onClicked: row.picked(index)
            }
        }
    }
}
