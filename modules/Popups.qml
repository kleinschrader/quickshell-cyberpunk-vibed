pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Incoming notifications, top right under the clock.
PanelWindow {
    id: root

    screen: Ui.screen
    visible: Notifs.popups.length > 0 && Ui.open !== "deck"
    color: "transparent"
    implicitWidth: 380
    implicitHeight: Math.max(1, stack.implicitHeight)
    exclusionMode: ExclusionMode.Normal
    anchors { top: true; right: true }
    margins { top: Theme.barDrop + 10; right: 20 }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "netrunner-popups"

    Column {
        id: stack
        width: parent.width
        spacing: 10

        Repeater {
            model: ScriptModel { values: Notifs.popups }

            NotifCard {
                id: card
                required property var modelData
                readonly property int life: Notifs.timeout(modelData)
                property real remaining: 1

                notif: modelData
                width: stack.width

                transform: Translate { id: slide }
                NumberAnimation {
                    target: slide
                    property: "x"
                    running: true
                    from: Theme.motion ? 60 : 0
                    to: 0
                    duration: Theme.normal
                    easing.type: Easing.OutCubic
                }

                // Time left. Hovering pauses it.
                Rectangle {
                    anchors { left: parent.left; bottom: parent.bottom }
                    width: (parent.width - parent.br) * card.remaining
                    height: 2
                    color: Theme.red
                    visible: card.life > 0
                }
                NumberAnimation on remaining {
                    running: card.life > 0
                    paused: running && card.hovered
                    from: 1
                    to: 0
                    duration: Math.max(1, card.life)
                    onFinished: Notifs.hide(card.modelData)
                }
            }
        }
    }
}
