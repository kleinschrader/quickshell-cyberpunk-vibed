import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Full-screen layer behind a panel. Clicking outside or pressing Esc closes it.
PanelWindow {
    id: root

    property bool dim: true
    default property alias content: holder.data

    screen: Ui.screen
    color: "transparent"
    // Dimmed panels cover the bar too, so its lower edge is not cut in half
    exclusionMode: dim ? ExclusionMode.Ignore : ExclusionMode.Normal
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "netrunner-panel"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
        visible: root.dim
        NumberAnimation on opacity { from: 0; to: 1; duration: Theme.normal }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.close()
    }

    FocusScope {
        id: holder
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.close()
    }
}
