pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

PanelWindow {
    id: root

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int activeWorkspace: monitor?.activeWorkspace?.id ?? 1
    readonly property int full: Theme.barHeight + Theme.barDrop

    color: "transparent"
    implicitHeight: full
    exclusiveZone: Theme.barHeight
    anchors { top: true; left: true; right: true }
    WlrLayershell.namespace: "netrunner-bar"

    // One silhouette: the vitals and clock sections hang lower than the middle
    Shape {
        id: hull
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        readonly property real l: vitals.width + 12
        readonly property real r: width - clock.width - 12
        readonly property real hi: Theme.barHeight - 0.5
        readonly property real lo: root.full - 0.5
        readonly property real d: Theme.barDrop

        ShapePath {
            fillColor: Theme.bg
            strokeColor: "transparent"
            startX: 0; startY: 0
            PathLine { x: hull.width; y: 0 }
            PathLine { x: hull.width; y: hull.lo }
            PathLine { x: hull.r; y: hull.lo }
            PathLine { x: hull.r - hull.d; y: hull.hi }
            PathLine { x: hull.l + hull.d; y: hull.hi }
            PathLine { x: hull.l; y: hull.lo }
            PathLine { x: 0; y: hull.lo }
            PathLine { x: 0; y: 0 }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.redMid
            strokeWidth: 1
            startX: 0; startY: hull.lo
            PathLine { x: hull.l; y: hull.lo }
            PathLine { x: hull.l + hull.d; y: hull.hi }
            PathLine { x: hull.r - hull.d; y: hull.hi }
            PathLine { x: hull.r; y: hull.lo }
            PathLine { x: hull.width; y: hull.lo }
        }
    }

    // Vitals: battery as the health bar, memory as cyberdeck RAM. Without a
    // battery the bar shows the GPU, since the CPU already has the big number
    Item {
        id: vitals
        width: 268
        height: root.full

        readonly property bool low: Sys.hasBattery && !Sys.charging && Sys.charge <= 0.2
        readonly property real main: Sys.hasBattery ? Sys.charge : Sys.hasGpu ? Sys.gpu : Sys.cpu

        // Total CPU load, 00.0 to 99.9: two big digits, then the decimal
        // stacked on a percent sign
        Item {
            id: big
            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
            width: 54
            height: 40
            readonly property color tone: Sys.cpu >= 0.9 ? Theme.yellow : Theme.red
            readonly property string digits: Math.min(99.9, Sys.cpu * 100).toFixed(1).padStart(4, "0")

            Repeater {
                model: 2
                // Fixed cells, so nothing shifts when a narrow 1 comes along
                Label {
                    required property int index
                    x: index * 18
                    y: -4
                    width: 18
                    height: 32
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideNone
                    text: big.digits[index]
                    font.pixelSize: 33
                    font.weight: Font.Bold
                    // A leading zero is only a placeholder, so keep it dim
                    color: index === 0 && text === "0" ? Theme.redDim : big.tone
                }
            }
            Label {
                x: 37
                y: -1
                height: 14
                text: "." + big.digits[3]
                font.pixelSize: 17
                font.weight: Font.Bold
                color: big.tone
            }
            Label {
                x: 38
                y: 13
                height: 12
                text: "%"
                font.pixelSize: 14
                font.weight: Font.Bold
                color: big.tone
            }
            Label {
                x: 2
                anchors.bottom: parent.bottom
                height: 13
                text: "CPU"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: big.tone
            }
        }

        Column {
            anchors { left: big.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
            spacing: 5

            Row {
                spacing: 8
                SegBar {
                    width: 132
                    height: 12
                    cells: 22
                    gap: 1
                    value: vitals.main
                    on: vitals.low || (!Sys.hasBattery && vitals.main >= 0.9) ? Theme.yellow : Theme.red
                    anchors.verticalCenter: parent.verticalCenter
                }
                Label {
                    text: Sys.hasBattery ? (Sys.charging ? "CHG" : "BAT") : Sys.hasGpu ? "GPU" : "CPU"
                    height: 14
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: Sys.charging ? Theme.cyan : Theme.red
                }
            }
            Row {
                spacing: 8
                SegBar {
                    width: 132
                    height: 6
                    cells: 10
                    gap: 3
                    value: Sys.mem
                    off: Theme.cyanDim
                    anchors.verticalCenter: parent.verticalCenter
                }
                Label {
                    text: "RAM"
                    height: 14
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: Theme.cyan
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Ui.toggle("deck")
        }
    }

    // Workspaces
    Row {
        id: spaces
        anchors { left: vitals.right; leftMargin: 38 }
        height: Theme.barHeight - 1
        spacing: 4

        Repeater {
            model: Math.max(5, root.activeWorkspace, ...Hyprland.workspaces.values.map(w => w.id))

            Item {
                id: space
                required property int index
                readonly property int wsId: index + 1
                readonly property HyprlandWorkspace ws: Hyprland.workspaces.values.find(w => w.id === wsId) ?? null
                readonly property bool active: wsId === root.activeWorkspace
                readonly property bool urgent: ws?.urgent ?? false

                width: 30
                height: parent.height

                Plate {
                    anchors.centerIn: parent
                    width: 28
                    height: 22
                    br: 7
                    fill: space.active ? Theme.cyan : space.urgent ? Theme.yellow : spaceArea.containsMouse ? Theme.redDim : "transparent"
                    stroke: space.active ? Theme.cyan : space.urgent ? Theme.yellow : space.ws || spaceArea.containsMouse ? Theme.redMid : "transparent"

                    Label {
                        anchors.centerIn: parent
                        text: space.wsId
                        font.weight: Font.Bold
                        color: space.active || space.urgent ? Theme.ink : space.ws ? Theme.red : Theme.redMid
                    }
                }

                MouseArea {
                    id: spaceArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Ui.focusWorkspace(space.wsId)
                }
            }
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            property real turned: 0
            onWheel: e => {
                turned += e.angleDelta.y;
                if (Math.abs(turned) < 120) return;
                const next = root.activeWorkspace + (turned < 0 ? 1 : -1);
                turned = 0;
                if (next >= 1) Ui.focusWorkspace(next);
            }
        }
    }

    // Focused window, marked like the tracked quest
    Row {
        id: focused
        // Not Hyprland.activeToplevel: that stays null until focus first changes
        readonly property Toplevel win: {
            const w = ToplevelManager.activeToplevel;
            return w?.activated && [...w.screens].includes(root.screen) ? w : null;
        }

        anchors { left: spaces.right; leftMargin: 22 }
        height: Theme.barHeight - 1
        spacing: 10
        visible: win !== null && title.width > 60

        Rectangle {
            width: 8
            height: 8
            rotation: 45
            color: Theme.yellow
            anchors.verticalCenter: parent.verticalCenter
        }
        Label {
            id: title
            height: parent.height
            width: Math.min(implicitWidth, status.x - focused.x - 46)
            text: focused.win?.title ?? ""
            color: Theme.yellow
        }
    }

    component Stat: Item {
        id: stat
        property string label
        property string value
        property color tone: Theme.cyan
        signal clicked()
        signal rightClicked()
        signal scrolled(int direction)

        implicitWidth: statRow.implicitWidth
        Layout.fillHeight: true

        Row {
            id: statRow
            height: parent.height
            spacing: 6
            Label {
                height: parent.height
                text: stat.label
                color: Theme.red
                font.weight: Font.DemiBold
            }
            Label {
                height: parent.height
                width: Math.min(implicitWidth, 150)
                text: stat.value
                color: statArea.containsMouse ? Theme.text : stat.tone
                font.weight: Font.DemiBold
            }
        }
        MouseArea {
            id: statArea
            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: e => e.button === Qt.RightButton ? stat.rightClicked() : stat.clicked()
            onWheel: e => stat.scrolled(e.angleDelta.y > 0 ? 1 : -1)
        }
    }

    RowLayout {
        id: status
        anchors { right: clock.left; rightMargin: 40 }
        height: Theme.barHeight - 1
        spacing: 20

        Stat {
            readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? null
            visible: player !== null
            label: "PLAY"
            value: player?.trackTitle || player?.identity || ""
            onClicked: Ui.toggle("deck")
        }

        Row {
            visible: SystemTray.items.values.length > 0
            spacing: 10
            Layout.alignment: Qt.AlignVCenter

            Repeater {
                model: SystemTray.items

                IconImage {
                    id: tray
                    required property SystemTrayItem modelData
                    implicitSize: 18
                    source: modelData.icon

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: e => {
                            const item = tray.modelData;
                            if (e.button === Qt.MiddleButton) {
                                item.secondaryActivate();
                            } else if (item.hasMenu && (e.button === Qt.RightButton || item.onlyMenu)) {
                                const at = tray.mapToItem(null, 0, Theme.barHeight - 4);
                                item.display(root, at.x, at.y);
                            } else if (e.button === Qt.LeftButton) {
                                item.activate();
                            }
                        }
                    }
                }
            }
        }

        Stat {
            visible: Sys.temp > 0
            label: "TEMP"
            value: Sys.temp + "°"
            tone: Sys.temp >= 85 ? Theme.yellow : Theme.cyan
            onClicked: Ui.toggle("deck")
        }
        Stat {
            label: "NET"
            value: Net.label
            tone: Net.online ? Theme.cyan : Theme.redMid
            onClicked: Ui.toggle("deck")
        }
        Stat {
            visible: Blue.connected.length > 0
            label: "BT"
            value: Blue.connected[0]?.name ?? ""
            onClicked: Ui.toggle("deck")
        }
        Stat {
            visible: Audio.ready
            label: "VOL"
            value: Audio.muted ? "Mute" : Math.round(Audio.volume * 100)
            tone: Audio.muted ? Theme.redMid : Theme.cyan
            onClicked: Audio.toggleMute()
            onRightClicked: Ui.toggle("mixer")
            onScrolled: dir => Audio.setVolume(Audio.volume + dir * 0.05)
        }
    }

    Item {
        id: clock
        anchors.right: parent.right
        width: 138
        height: root.full

        SystemClock { id: time; precision: SystemClock.Minutes }

        Label {
            id: hours
            anchors { left: parent.left; leftMargin: 4; verticalCenter: parent.verticalCenter }
            text: Qt.formatDateTime(time.date, "HH:mm")
            font.pixelSize: 32
            font.weight: Font.Bold
            color: Theme.cyan
        }
        Column {
            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            Repeater {
                model: ["ddd", "d MMM"]
                Label {
                    required property string modelData
                    anchors.right: parent?.right
                    text: Qt.formatDateTime(time.date, modelData)
                    height: 16
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: Theme.red
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Ui.toggle("deck")
        }

        // Unread log marker
        Rectangle {
            anchors { right: parent.right; top: parent.top; margins: 6 }
            width: 6
            height: 6
            rotation: 45
            color: Theme.yellow
            visible: Notifs.history.length > 0
        }
    }
}
