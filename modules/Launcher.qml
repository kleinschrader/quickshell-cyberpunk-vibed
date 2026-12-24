pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.flavor
import qs.services

// App launcher laid out like the quickhack list: names left, details right.
Overlay {
    id: root

    readonly property DesktopEntry selected: list.currentItem?.modelData ?? null

    readonly property var results: {
        const q = input.text.trim().toLowerCase();
        const apps = DesktopEntries.applications.values.filter(a => !a.noDisplay);
        if (!q) return apps.sort((a, b) => a.name.localeCompare(b.name));
        return apps.map(app => ({ app, score: score(app, q) }))
            .filter(r => r.score > 0)
            .sort((a, b) => b.score - a.score || a.app.name.localeCompare(b.app.name))
            .map(r => r.app);
    }

    // Select on hover only once the mouse really moves, not when the
    // launcher opens or scrolls underneath it
    property var pointer: null
    function hovered(index: int, at: point): void {
        if (pointer && (pointer.x !== at.x || pointer.y !== at.y)) list.currentIndex = index;
        pointer = at;
    }

    function score(app: var, q: string): real {
        const name = app.name.toLowerCase();
        if (name.startsWith(q)) return 5;
        if (name.split(/[\s\-_]+/).some(w => w.startsWith(q))) return 4;
        if (name.includes(q)) return 3;
        const extra = [app.genericName, app.id, ...(app.keywords ?? [])].join(" ").toLowerCase();
        if (extra.includes(q)) return 2;
        let i = 0;
        for (const c of name) if (c === q[i]) i++;
        return i >= q.length ? 1 : 0;
    }

    function launch(app: var): void {
        if (!app) return;
        Ui.close();
        if (app.runInTerminal)
            Quickshell.execDetached({
                command: [...Theme.terminal, ...app.command],
                workingDirectory: app.workingDirectory
            });
        else
            app.execute();
    }

    Plate {
        id: panel
        anchors.centerIn: parent
        width: 780
        height: 540
        br: 26

        NumberAnimation on opacity { from: 0; to: 1; duration: Theme.fast }

        MouseArea { anchors.fill: parent }

        Label {
            id: prompt
            anchors { left: parent.left; leftMargin: 26; top: parent.top; topMargin: 18 }
            height: 40
            text: "RUN"
            font.pixelSize: 26
            font.weight: Font.Bold
            color: Theme.red
        }

        TextInput {
            id: input
            anchors { left: prompt.right; leftMargin: 16; right: count.left; rightMargin: 16; verticalCenter: prompt.verticalCenter }
            focus: true
            clip: true
            color: Theme.cyan
            selectionColor: Theme.cyan
            selectedTextColor: Theme.ink
            font.family: Theme.font
            font.pixelSize: 26
            font.weight: Font.DemiBold
            onTextChanged: list.currentIndex = 0
            onAccepted: root.launch(root.selected)

            cursorDelegate: Rectangle {
                width: 10
                color: Theme.cyan
                visible: input.cursorVisible
            }

            Label {
                anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                visible: input.text === ""
                text: "what do you need?"
                font.pixelSize: 22
                color: Theme.redMid
            }

            Keys.onPressed: e => {
                const ctrl = e.modifiers & Qt.ControlModifier;
                if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab || (ctrl && (e.key === Qt.Key_N || e.key === Qt.Key_J)))
                    list.incrementCurrentIndex();
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab || (ctrl && (e.key === Qt.Key_P || e.key === Qt.Key_K)))
                    list.decrementCurrentIndex();
                else return;
                e.accepted = true;
            }
        }

        Label {
            id: count
            anchors { right: parent.right; rightMargin: 26; verticalCenter: prompt.verticalCenter }
            text: root.results.length
            font.pixelSize: 20
            font.weight: Font.DemiBold
            color: Theme.redMid
        }

        Rectangle {
            id: rule
            anchors { left: parent.left; right: parent.right; top: prompt.bottom; topMargin: 12; leftMargin: 1; rightMargin: 1 }
            height: 1
            color: Theme.redDim
        }

        ListView {
            id: list
            anchors { left: parent.left; leftMargin: 26; top: rule.bottom; topMargin: 16; bottom: parent.bottom; bottomMargin: 20 }
            width: 420
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: Theme.fast
            keyNavigationWraps: true
            model: ScriptModel { values: root.results }

            delegate: Plate {
                id: row
                required property DesktopEntry modelData
                required property int index
                readonly property bool current: ListView.isCurrentItem

                width: list.width
                height: 46
                br: 10
                fill: current ? Theme.cyan : rowArea.containsMouse ? Theme.redDim : Theme.bgRaised
                stroke: current ? Theme.cyan : Theme.redDim

                AppIcon {
                    id: rowIcon
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    icon: row.modelData.icon
                    name: row.modelData.name
                    tint: row.current ? Theme.ink : Theme.red
                }
                Label {
                    anchors { left: rowIcon.right; leftMargin: 12; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    text: row.modelData.name
                    font.pixelSize: 19
                    font.weight: Font.DemiBold
                    color: row.current ? Theme.ink : Theme.red
                }
                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.launch(row.modelData)
                    onPositionChanged: e => root.hovered(row.index, rowArea.mapToItem(null, e.x, e.y))
                }
            }
        }

        Label {
            anchors { left: list.left; top: list.top; topMargin: 8 }
            visible: root.results.length === 0
            text: "never heard of it"
            font.pixelSize: 19
            color: Theme.red
        }

        // Every app gets its own barcode
        Column {
            anchors { left: list.right; leftMargin: 28; bottom: parent.bottom; bottomMargin: 24 }
            visible: Theme.showFlavor && root.selected !== null
            spacing: 4
            Barcode { width: 180; height: 30; code: root.selected?.id ?? "" }
            Micro { width: 240; text: root.selected?.id ?? "" }
        }
        EdgeTab { x: parent.width; y: 120; height: 170 }

        // Details for the selected entry
        Column {
            anchors { left: list.right; leftMargin: 28; right: parent.right; rightMargin: 26; top: list.top }
            visible: root.selected !== null
            spacing: 12

            AppIcon {
                width: 72
                height: 72
                icon: root.selected?.icon ?? ""
                name: root.selected?.name ?? ""
                tint: Theme.cyan
            }
            Label {
                width: parent.width
                text: root.selected?.name ?? ""
                font.pixelSize: 26
                font.weight: Font.Bold
                color: Theme.cyan
                wrapMode: Text.Wrap
                maximumLineCount: 2
                lineHeight: 0.85
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: root.selected?.comment || root.selected?.genericName || ""
                font.pixelSize: 17
                wrapMode: Text.Wrap
                maximumLineCount: 5
            }
            Rectangle {
                width: parent.width
                height: 1
                color: Theme.redDim
            }
            Label {
                width: parent.width
                text: root.selected?.command.join(" ") ?? ""
                color: Theme.redMid
                wrapMode: Text.WrapAnywhere
                maximumLineCount: 3
            }
        }
    }
}
