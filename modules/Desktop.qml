pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.config
import qs.flavor
import qs.sections
import qs.services

// Dashboard across the whole screen. Lives below windows and only shows
// while this monitor's current workspace is empty.
PanelWindow {
    id: root

    readonly property int workspace: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? -1
    readonly property bool empty: workspace !== -1
        && !Hyprland.toplevels.values.some(t => t.workspace?.id === workspace && !isPopup(t))
    readonly property bool shown: started && empty

    // Steam's notifications are real windows, but should not hide the dashboard
    function isPopup(t: var): bool { return /^notificationtoasts/.test(t.title); }

    // The window list arrives just after startup. Wait for it once, so the
    // dashboard does not flash up over a workspace that has windows.
    property bool started: false
    Timer { interval: 500; running: true; onTriggered: root.started = true }

    // The window itself always stays open and only its content is toggled.
    // Reopening it would add a delay and Hyprland's layer animation.
    mask: shown ? null : nothing
    Region { id: nothing }
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "netrunner-desktop"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None // for Wi-Fi passwords

    component Panel: Plate {
        id: plate
        default property alias content: inner.data
        property bool rail: false
        property int tab: 0      // 1 puts the edge tab right, -1 left
        Layout.fillWidth: true
        implicitHeight: inner.implicitHeight + 56
        br: 26

        Rail {
            visible: Theme.showFlavor && plate.rail
            anchors { left: parent.left; leftMargin: 9; top: parent.top; topMargin: 28; bottom: parent.bottom; bottomMargin: 28 }
        }
        EdgeTab {
            visible: Theme.showFlavor && plate.tab !== 0
            flip: plate.tab < 0
            x: flip ? -width : plate.width
            y: 40
            height: Math.min(plate.height * 0.4, 130)
        }

        ColumnLayout {
            id: inner
            anchors { fill: parent; margins: 28 }
            spacing: 18
        }
    }

    component Title: Label {
        color: Theme.red
        font.pixelSize: 26
        font.weight: Font.Bold
    }

    // Two side columns. The centre stays free for the wallpaper.
    Item {
        id: grid
        readonly property real columnWidth: Math.min(480, (width - 40) / 2)

        anchors { fill: parent; margins: 20 }
        visible: root.shown

        ColumnLayout {
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            width: grid.columnWidth
            spacing: 20

            Panel {
                tab: 1
                RowLayout {
                    Layout.fillWidth: true
                    Title { text: "System"; Layout.fillWidth: true }
                    ColumnLayout {
                        spacing: 1
                        Barcode { code: Sys.host + Sys.kernel; Layout.alignment: Qt.AlignRight }
                        Micro { text: Sys.kernel; Layout.alignment: Qt.AlignRight }
                    }
                }
                Load { Layout.fillWidth: true; big: true }
            }
            Panel {
                rail: true
                Sliders { Layout.fillWidth: true; big: true }
            }
            Panel {
                visible: Net.wifi !== null
                tab: 1
                rail: true
                HoverHandler { id: overWifi }
                Wifi {
                    Layout.fillWidth: true
                    expanded: true
                    collapsible: false
                    big: true
                    rows: root.height < 1100 ? 3 : 5
                    scan: root.shown && overWifi.hovered
                }
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                Layout.fillWidth: true
                spacing: 20
                HudButton {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1 // equal shares
                    implicitHeight: 52
                    fill: hot ? Theme.redDim : Theme.bg
                    text: "Run an app"
                    onClicked: Ui.toggle("launcher")
                }
                HudButton {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1 // equal shares
                    implicitHeight: 52
                    fill: hot ? Theme.redDim : Theme.bg
                    text: "Mixer"
                    onClicked: Ui.toggle("mixer")
                }
                HudButton {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1 // equal shares
                    implicitHeight: 52
                    fill: hot ? Theme.redDim : Theme.bg
                    text: "Power"
                    onClicked: Ui.toggle("session")
                }
            }
        }

        ColumnLayout {
            anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
            width: grid.columnWidth
            spacing: 20

            // Grows with its messages, then scrolls once it reaches the clock
            Panel {
                Layout.fillHeight: true
                Layout.maximumHeight: implicitHeight
                tab: -1
                rail: true
                Messages { big: true; Layout.fillWidth: true; Layout.fillHeight: true }
            }
            Item { Layout.fillHeight: true }
            Panel {
                visible: Blue.available
                tab: -1
                rail: true
                Blues {
                    Layout.fillWidth: true
                    big: true
                    rows: root.height < 1100 ? 2 : 3
                }
            }
            Panel {
                visible: Sys.coreThreads.length > 0
                tab: -1
                RowLayout {
                    Layout.fillWidth: true
                    Title { text: "Cores"; Layout.fillWidth: true }
                    ColumnLayout {
                        spacing: 0
                        Micro { text: Sys.cpuModel; Layout.alignment: Qt.AlignRight }
                        Micro {
                            text: `${Sys.coreThreads.length} cores // ${Sys.coreThreads.reduce((n, c) => n + c.length, 0)} threads`
                            Layout.alignment: Qt.AlignRight
                        }
                    }
                }
                Cores { Layout.fillWidth: true }
            }
            Panel {
                visible: media.player !== null
                Media { id: media; Layout.fillWidth: true }
            }
            ClockPlate { Layout.fillWidth: true }
        }
    }
}
