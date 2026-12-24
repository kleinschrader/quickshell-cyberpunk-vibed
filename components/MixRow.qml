pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.config
import qs.services

// One mixer line: a device or an app, with volume, mute, level and routing.
Item {
    id: root

    required property PwNode node
    readonly property var props: node?.properties ?? ({})
    readonly property bool isApp: node?.isStream ?? false
    readonly property bool output: node?.isSink ?? false
    readonly property string name: isApp ? props["application.name"] || node?.description || node?.name || ""
        : node?.description || node?.name || ""

    // Devices an app could be moved to, and the one it uses now
    readonly property var targets: output ? Audio.outputs : Audio.inputs
    readonly property PwNode target: {
        if (!isApp) return null;
        const link = Pipewire.linkGroups.values.find(l => (output ? l.source : l.target) === node);
        return (output ? link?.target : link?.source) ?? null;
    }
    readonly property bool isDefault: node === (output ? Audio.sink : Audio.source)
    readonly property var ports: isApp ? [] : Cards.routesFor(node)

    // One line for a lone device, two when there is something below the bar
    implicitHeight: isApp || targets.length > 1 || ports.length > 1 ? 58 : 34

    PwNodePeakMonitor {
        id: peak
        node: root.node
        // Quickshell cannot meter mono streams and logs an error per buffer
        enabled: root.visible && root.node?.ready && !(root.node.audio?.channels ?? []).includes(PwAudioChannel.Mono)
    }

    AppIcon {
        id: icon
        visible: root.isApp
        y: 4
        width: root.isApp ? 36 : 0
        height: 36
        icon: root.isApp ? root.props["application.icon-name"] || (DesktopEntries.heuristicLookup(root.name)?.icon ?? "") : ""
        name: root.name
    }

    HudSlider {
        id: slider
        anchors { left: icon.right; leftMargin: root.isApp ? 14 : 0; right: parent.right }
        height: 28
        labelWidth: root.isApp ? 170 : 220
        label: root.name
        value: root.node?.audio?.volume ?? 0
        muted: root.node?.audio?.muted ?? false
        canMute: true
        onMoved: v => Audio.setNode(root.node, v)
        onMuteToggled: Audio.toggleNode(root.node)
    }

    // Live level, along the bottom edge of the slider
    Rectangle {
        x: slider.x + slider.labelWidth + 1
        y: 24
        width: (slider.width - slider.labelWidth - 10) * Math.min(1, Math.sqrt(peak.peak))
        height: 2
        color: peak.peak >= 0.95 ? Theme.yellow : Theme.red
        Behavior on width { NumberAnimation { duration: 60 } }
    }

    Label {
        anchors { left: slider.left; right: actions.left; rightMargin: 12; bottom: parent.bottom }
        height: 24
        visible: root.isApp && text !== root.name
        text: root.props["media.name"] ?? ""
        font.pixelSize: 14
        color: Theme.redMid
    }

    Row {
        id: actions
        anchors { right: parent.right; bottom: parent.bottom }
        spacing: 6

        // Ports, when the device has more than one
        Repeater {
            model: root.ports.length > 1 ? root.ports : []
            HudButton {
                required property var modelData
                implicitHeight: 24
                text: modelData.name
                active: modelData.active
                opacity: modelData.available ? 1 : 0.5
                onClicked: Cards.setRoute(root.node.id, modelData.index)
            }
        }
        HudButton {
            visible: !root.isApp && root.targets.length > 1
            implicitHeight: 24
            text: root.isDefault ? "Default" : "Make default"
            active: root.isDefault
            onClicked: Audio.setDefault(root.node)
        }
        // Click to move the app to the next device
        HudButton {
            visible: root.isApp && root.targets.length > 1
            width: Math.min(implicitWidth, 240)
            implicitHeight: 24
            text: "→ " + (root.target?.description || root.target?.name || "nowhere")
            onClicked: Audio.move(root.node, root.targets[(root.targets.indexOf(root.target) + 1) % root.targets.length])
        }
    }
}
