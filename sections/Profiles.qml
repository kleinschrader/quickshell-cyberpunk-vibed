pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services

// Power profile switch. Talks to tuned-ppd or power-profiles-daemon.
RowLayout {
    id: root
    property bool big: false

    visible: Sys.hasProfiles
    spacing: 8

    Label {
        Layout.preferredWidth: (root.big ? 120 : 88) - root.spacing
        text: "Profile"
        color: Theme.red
        font.pixelSize: root.big ? 20 : 16
        font.weight: Font.DemiBold
    }

    Repeater {
        model: [
            { name: "Saver", profile: PowerProfile.PowerSaver },
            { name: "Balanced", profile: PowerProfile.Balanced },
            { name: "Boost", profile: PowerProfile.Performance }
        ].filter(p => p.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)

        HudButton {
            required property var modelData
            Layout.fillWidth: true
            Layout.preferredWidth: 1 // equal shares
            text: modelData.name
            active: PowerProfiles.profile === modelData.profile
            onClicked: PowerProfiles.profile = modelData.profile
        }
    }
}
