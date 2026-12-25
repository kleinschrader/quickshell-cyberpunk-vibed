pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Polkit
import Quickshell.Wayland
import qs.elevate
import qs.services

// Asks for the password when an app wants to do something as root. The password
// goes straight to polkit, which decides.
Scope {
    PolkitAgent { id: agent }

    LazyLoader {
        active: agent.isActive

        PanelWindow {
            id: window
            readonly property AuthFlow flow: agent.flow

            screen: Ui.screen
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "netrunner-elevate"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            ElevateView {
                anchors.fill: parent
                message: window.flow?.message ?? ""
                icon: window.flow?.iconName ?? ""
                details: window.flow?.actionId ?? ""
                failed: window.flow?.failed ?? false
                notice: window.flow?.supplementaryMessage ?? ""
                busy: !(window.flow?.isResponseRequired ?? false)
                plain: window.flow?.responseVisible ?? false
                onAllowed: password => window.flow.submit(password)
                onDenied: window.flow.cancelAuthenticationRequest()
            }
        }
    }
}
