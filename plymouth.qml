pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.flavor

// Draws the images for the boot theme from the same parts as the shell.
// Run `qs -p plymouth.qml` after changing Theme.qml, then plymouth/install.sh.
ShellRoot {
    id: root

    readonly property var codes: ["1C", "55", "7A", "BD", "E9", "FF"]
    readonly property var titles: ({ boot: "JACKING IN", shutdown: "JACK OUT", reboot: "JACK OUT", update: "UPDATING" })
    readonly property var hints: ({
        boot: "waking up", shutdown: "go touch grass", reboot: "off and on again", update: "don't unplug me",
        enter: "password, then enter", bad: "nope, try again", caps: "caps lock is on"
    })
    property int pending: 0

    function save(item: Item, name: string): void {
        pending++;
        item.grabToImage(r => {
            if (!r.saveToFile(Quickshell.shellPath(`plymouth/netrunner/${name}.png`))) console.error("Could not save", name);
            if (--pending === 0) Qt.quit();
        });
    }

    // Panel outline with room for the tabs on both sides
    component Panel: Item {
        id: frame
        property bool bad: false
        property alias title: heading.text
        width: 806
        height: 180

        Plate {
            x: 6
            width: 794
            height: parent.height
            br: 26
            stroke: frame.bad ? Theme.yellow : Theme.redMid

            Label {
                id: heading
                x: 32
                y: 22
                font.pixelSize: 26
                font.weight: Font.Bold
                color: Theme.red
            }
            Hazard {
                anchors { right: parent.right; rightMargin: 46; bottom: parent.bottom; bottomMargin: 26 }
                width: 180
                tint: frame.bad ? Theme.yellow : Theme.redDim
            }
            EdgeTab { x: parent.width; y: 30; height: 90 }
            EdgeTab { flip: true; x: -width; y: parent.height - 120; height: 90 }
        }
    }

    component Slot: Plate {
        property string name
        property string code
        width: 40
        height: 44
        br: 8
        fill: code ? Theme.cyanDim : Theme.bgRaised
        stroke: name === "slot-empty" ? Theme.redDim : Theme.cyan
        Label {
            anchors.centerIn: parent
            text: parent.code
            color: Theme.cyan
            font.pixelSize: 20
            font.weight: Font.Bold
        }
    }

    // A title, optionally torn into its colours
    component Title: Item {
        id: title
        property string name
        property string text
        property real split: 0
        width: 300
        height: 36
        Repeater {
            model: title.split ? [[-1, Theme.cyan], [1, Theme.yellow], [0, Theme.red]] : [[0, Theme.red]]
            Label {
                required property var modelData
                x: 10 + modelData[0] * title.split
                text: title.text
                color: modelData[1]
                font.pixelSize: 26
                font.weight: Font.Bold
            }
        }
    }

    PanelWindow {
        implicitWidth: 1
        implicitHeight: 1
        anchors { left: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}

        Item {
            id: sheet
            Panel { property string file: "panel" }
            Panel { property string file: "panel-lock"; title: "LOCKED" }
            Panel { property string file: "panel-bad"; title: "LOCKED"; bad: true }

            Slot { property string file: name; name: "slot-empty" }
            Slot { property string file: name; name: "slot-next" }
            Rectangle { property string file: "cell-on"; width: 10; height: 18; color: Theme.red }
            Rectangle { property string file: "cell-off"; width: 10; height: 18; color: Theme.redDim }
            Barcode { property string file: "barcode"; code: "netrunner"; width: 180; height: 24 }
            Binary { property string file: "binary"; word: "WAKE UP" }

            Repeater {
                model: root.codes
                Slot { required property int index; required property string modelData; property string file: `slot-${index}`; code: modelData }
            }
            Repeater {
                model: Object.keys(root.titles)
                Title { required property string modelData; property string file: `title-${modelData}`; text: root.titles[modelData] }
            }
            Repeater {
                model: Object.keys(root.titles)
                Title { required property string modelData; property string file: `title-${modelData}-glitch`; text: root.titles[modelData]; split: 6 }
            }
            Repeater {
                model: Object.keys(root.hints)
                Label {
                    required property string modelData
                    property string file: `hint-${modelData}`
                    text: root.hints[modelData]
                    font.pixelSize: 18
                    color: modelData === "bad" || modelData === "caps" ? Theme.yellow : Theme.redMid
                }
            }
        }
    }

    Timer {
        interval: 800 // fonts and canvases need a moment
        running: true
        onTriggered: {
            for (const item of sheet.children) if (item.file) root.save(item, item.file);
        }
    }
}
