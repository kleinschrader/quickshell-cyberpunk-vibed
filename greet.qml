import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Greetd
import qs.greet

// Login screen for greetd, in the style of the lock screen. Install it with
// greet/install.sh. Outside greetd it opens as a preview window instead.
ShellRoot {
    Component.onCompleted: Quickshell.watchFiles = false

    Choices { id: offered }

    GreetContext {
        id: greeter
        user: offered.users[0] ?? ""
        command: offered.sessions[offered.preferredSession]?.command ?? []
    }

    Variants {
        model: Greetd.available ? Quickshell.screens : []

        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "netrunner-greeter"
            color: "black"

            GreetView { anchors.fill: parent; context: greeter; choices: offered }
        }
    }

    LazyLoader {
        active: !Greetd.available

        FloatingWindow {
            title: "greeter preview"
            implicitWidth: 1600
            implicitHeight: 900
            color: "black"

            GreetView { anchors.fill: parent; context: greeter; choices: offered }
        }
    }
}
