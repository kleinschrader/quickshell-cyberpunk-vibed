import QtQuick
import Quickshell
import qs.config
import qs.flavor

// Big clock and date. Sits bottom right on the dashboard and lock screen.
Plate {
    implicitHeight: 232
    br: 26

    SystemClock { id: time; precision: SystemClock.Minutes }

    Binary {
        anchors { left: parent.left; leftMargin: 20; top: parent.top; topMargin: 24 }
        word: "SAMURAI"
    }
    Hazard { anchors { left: parent.left; leftMargin: 20; bottom: parent.bottom; bottomMargin: 38 } }

    Label {
        id: hours
        anchors { right: parent.right; rightMargin: 28; top: parent.top; topMargin: 6 }
        text: Qt.formatDateTime(time.date, "HH:mm")
        font.pixelSize: 150
        font.weight: Font.Bold
        height: 160
        color: Theme.cyan
    }
    Label {
        anchors { right: hours.right; bottom: parent.bottom; bottomMargin: 28 }
        text: Qt.formatDateTime(time.date, "dddd d MMMM")
        font.pixelSize: 30
        font.weight: Font.DemiBold
        color: Theme.red
    }
}
