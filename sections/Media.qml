pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.components
import qs.config
import qs.services

// Current track and playback buttons. Hidden when nothing can play.
RowLayout {
    id: media
    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    visible: player !== null
    spacing: 14

    Image {
        Layout.preferredWidth: 64
        Layout.preferredHeight: 64
        visible: status === Image.Ready
        source: media.player?.trackArtUrl ?? ""
        sourceSize: Qt.size(128, 128)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Label {
            Layout.fillWidth: true
            text: media.player?.trackTitle || media.player?.identity || ""
            color: Theme.cyan
            font.pixelSize: 19
            font.weight: Font.Bold
        }
        Label {
            Layout.fillWidth: true
            visible: text !== ""
            text: media.player?.trackArtist ?? ""
        }
        Row {
            spacing: 8
            Layout.topMargin: 4
            HudButton { text: "Prev"; enabled: media.player?.canGoPrevious ?? false; onClicked: media.player.previous() }
            HudButton {
                text: media.player?.isPlaying ? "Pause" : "Play"
                active: media.player?.isPlaying ?? false
                enabled: media.player?.canTogglePlaying ?? false
                onClicked: media.player.togglePlaying()
            }
            HudButton { text: "Next"; enabled: media.player?.canGoNext ?? false; onClicked: media.player.next() }
        }
    }
}
