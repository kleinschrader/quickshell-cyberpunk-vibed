pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.flavor
import qs.services

// Audio mixer: apps and outputs, microphones and recorders, card settings.
Overlay {
    id: root

    readonly property var tabs: ["Playback", "Inputs", "Devices"]
    property int tab: Ui.mixerTab

    // Nodes can only be read and changed while tracked
    PwObjectTracker { objects: [...Audio.outputs, ...Audio.inputs, ...Audio.streams, ...Audio.recorders] }

    Component.onCompleted: Cards.refresh()
    Connections {
        target: Pipewire.nodes
        function onValuesChanged() { Cards.refresh(); }
    }

    Plate {
        id: panel
        anchors.centerIn: parent
        width: 720
        height: 84 + view.height + 28
        br: 26
        focus: true

        NumberAnimation on opacity { from: 0; to: 1; duration: Theme.fast }

        Keys.onPressed: e => {
            const n = root.tabs.length;
            if (e.key === Qt.Key_Tab || e.key === Qt.Key_Right) Ui.mixerTab = (root.tab + 1) % n;
            else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Left) Ui.mixerTab = (root.tab + n - 1) % n;
            else return;
            e.accepted = true;
        }

        MouseArea { anchors.fill: parent }
        EdgeTab { x: parent.width; y: 40; height: Math.min(parent.height * 0.5, 150) }
        Rail { anchors { left: parent.left; leftMargin: 9; top: parent.top; topMargin: 28; bottom: parent.bottom; bottomMargin: 28 } }

        GlitchLabel {
            id: title
            anchors { left: parent.left; leftMargin: 28; top: parent.top; topMargin: 24 }
            text: "MIXER"
        }
        Hazard { anchors { left: title.right; leftMargin: 20; verticalCenter: title.verticalCenter } }
        Row {
            anchors { right: parent.right; rightMargin: 28; verticalCenter: title.verticalCenter }
            spacing: 8
            Repeater {
                model: root.tabs
                HudButton {
                    required property string modelData
                    required property int index
                    text: modelData
                    active: root.tab === index
                    onClicked: Ui.mixerTab = index
                }
            }
        }

        Flickable {
            id: view
            anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 28; rightMargin: 28; topMargin: 84 }
            height: Math.min(contentHeight, root.height - 260)
            contentHeight: page.item?.implicitHeight ?? 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            // Only the open tab exists, so meters never listen in the background
            Loader {
                id: page
                width: view.width
                sourceComponent: [playback, inputs, devices][root.tab]
            }
        }
    }

    Component {
        id: playback
        Column {
            spacing: 18
            MixSection { title: "Outputs"; nodes: Audio.outputs; empty: "no speakers, no headphones, no nothing" }
            MixSection { title: "Apps"; nodes: Audio.streams; empty: "nobody's making noise" }
        }
    }

    Component {
        id: inputs
        Column {
            spacing: 18
            MixSection { title: "Microphones"; nodes: Audio.inputs; empty: "no mics" }
            MixSection { title: "Listening"; nodes: Audio.recorders; empty: "nobody's listening" }
        }
    }

    Component {
        id: devices
        Column {
            id: cardList
            spacing: 22

            Repeater {
                model: Cards.cards
                Column {
                    id: card
                    required property var modelData
                    width: cardList.width
                    spacing: 8

                    Label {
                        width: parent.width
                        text: card.modelData.name
                        color: Theme.red
                        font.pixelSize: 19
                        font.weight: Font.DemiBold
                    }
                    Flow {
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: card.modelData.profiles
                            HudButton {
                                required property var modelData
                                width: Math.min(implicitWidth, card.width)
                                text: modelData.name
                                active: modelData.index === card.modelData.profile
                                opacity: modelData.available || active ? 1 : 0.45
                                onClicked: Cards.setProfile(card.modelData.id, modelData.index)
                            }
                        }
                    }
                    Label {
                        width: parent.width
                        visible: text !== ""
                        text: card.modelData.routes.map(r => r.description + (r.available === "no" ? " (unplugged)" : "")).join(", ")
                        font.pixelSize: 14
                        color: Theme.redMid
                        wrapMode: Text.Wrap
                    }
                }
            }
            Label {
                visible: Cards.cards.length === 0
                text: "no sound cards"
                color: Theme.redMid
            }
        }
    }
}
