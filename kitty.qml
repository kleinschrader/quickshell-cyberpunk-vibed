pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.flavor

// Draws the faint graphics in the corner of the terminal (kitty/flavor.png).
// Run `qs -p kitty.qml` after changing Theme.qml.
ShellRoot {
    PanelWindow {
        implicitWidth: 1
        implicitHeight: 1
        anchors { left: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}

        Item {
            id: sheet
            width: 400
            height: 290

            // Breach Protocol grid. The path through it is in a different colour
            Grid {
                id: matrix
                anchors { right: rail.left; rightMargin: 26; top: parent.top; topMargin: 4 }
                columns: 6
                columnSpacing: 20
                rowSpacing: 9
                Repeater {
                    model: ["1C", "55", "BD", "1C", "E9", "55", "BD", "1C", "E9", "55", "1C", "7A", "55", "BD", "1C", "FF", "55", "E9",
                        "E9", "55", "7A", "1C", "BD", "1C", "1C", "FF", "55", "E9", "1C", "BD"]
                    Micro {
                        required property string modelData
                        required property int index
                        text: modelData
                        font.pixelSize: 17
                        color: [2, 14, 17, 29, 24].includes(index) ? Theme.cyanDim : Theme.flavor
                    }
                }
            }
            Rail {
                id: rail
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom; bottomMargin: 4 }
            }
            Rectangle {
                anchors { right: matrix.right; left: matrix.left; top: matrix.bottom; topMargin: 18 }
                height: 1
                color: Theme.flavor
            }
            Barcode {
                id: barcode
                anchors { right: matrix.right; bottom: hazard.top; bottomMargin: 14 }
                width: matrix.width
                height: 30
                code: "wake up"
            }
            Micro {
                anchors { left: barcode.left; bottom: parent.bottom; bottomMargin: 2 }
                text: "ice // down"
            }
            Hazard {
                id: hazard
                anchors { right: matrix.right; bottom: parent.bottom; bottomMargin: 5 }
                width: 120
                tint: Theme.flavor
            }
            Binary {
                anchors { right: matrix.left; rightMargin: 34; bottom: parent.bottom }
                word: "SAMURAI"
            }
        }
    }

    Timer {
        interval: 800 // fonts and canvases need a moment
        running: true
        onTriggered: {
            sheet.grabToImage(r => {
                if (!r.saveToFile(Quickshell.shellPath("kitty/flavor.png"))) console.error("Could not save the image");
                Qt.quit();
            });
        }
    }
}
