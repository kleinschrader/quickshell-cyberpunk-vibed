pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

// Volume, microphone, brightness and power profile.
ColumnLayout {
    id: root
    property bool big: false
    spacing: 4

    HudSlider {
        big: root.big
        Layout.fillWidth: true
        visible: Audio.ready
        label: "Volume"
        value: Audio.volume
        muted: Audio.muted
        canMute: true
        onMoved: v => Audio.setVolume(v)
        onMuteToggled: Audio.toggleMute()
    }
    HudSlider {
        big: root.big
        Layout.fillWidth: true
        visible: Audio.micReady
        label: "Mic"
        value: Audio.micVolume
        muted: Audio.micMuted
        canMute: true
        onMoved: v => Audio.setMicVolume(v)
        onMuteToggled: Audio.toggleMicMute()
    }
    HudSlider {
        big: root.big
        Layout.fillWidth: true
        visible: Sys.hasBacklight
        label: "Brightness"
        value: Sys.brightness
        onMoved: v => Sys.setBrightness(v)
    }
    Profiles {
        big: root.big
        Layout.fillWidth: true
        Layout.topMargin: 6
    }
}
