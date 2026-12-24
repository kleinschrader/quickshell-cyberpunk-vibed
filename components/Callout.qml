import QtQuick
import QtQuick.Layouts
import qs.config

// Details hanging off the bar above, joined to it by a bracket.
Row {
    id: root

    property bool big: false
    readonly property int textSize: big ? 18 : 15
    default property alias content: details.data

    Layout.leftMargin: big ? 120 : 88   // where a Gauge's bar starts
    spacing: 8

    Item {
        width: 12
        height: details.height
        Rectangle { width: 1; height: Math.round(parent.height / 2); color: Theme.redMid }
        Rectangle { y: Math.round(parent.height / 2); width: parent.width; height: 1; color: Theme.redMid }
    }
    Row {
        id: details
        spacing: 18
    }
}
