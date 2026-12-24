pragma Singleton

import QtQuick
import Quickshell

// Every colour, size and duration lives here. Edit this file to re-skin.
Singleton {
    id: root

    // Surfaces: near-black with a red cast, opaque enough for bright wallpapers
    readonly property color bg: "#fa0d0709"
    readonly property color bgRaised: "#ff1c0d10"
    readonly property color scrim: "#a6070305"

    // Red is structure: outlines, labels, idle controls
    readonly property color red: "#ff5a50"
    readonly property color redMid: "#d04d47"
    readonly property color redDim: "#5c2424"

    // Background details: barcodes, rulers, small print. Meant to be barely there
    readonly property color flavor: "#7d3431"
    readonly property bool showFlavor: true

    // Cyan is live: current values, selection
    readonly property color cyan: "#5ef6ff"
    readonly property color cyanDim: "#1d4d52"

    // Yellow is attention: the focused window, urgent things
    readonly property color yellow: "#fcee0a"

    readonly property color text: "#ffd8d2"
    readonly property color ink: "#0d0709"

    readonly property string font: medium.status === FontLoader.Ready ? medium.name.replace(" Medium", "") : "Commissioner"

    readonly property int barHeight: 34
    readonly property int barDrop: 14      // how far the two end sections hang lower
    readonly property int cut: 14          // chamfer size on panels

    // Set to false to disable all animation
    readonly property bool motion: true
    readonly property int fast: motion ? 110 : 0
    readonly property int normal: motion ? 200 : 0

    // Lock screen background. A PNG copy, because Qt cannot read webp here
    readonly property url wallpaper: Qt.resolvedUrl("../lock/wallpaper.png")

    // Used to launch entries marked Terminal=true
    readonly property list<string> terminal: ["kitty"]

    FontLoader { id: medium; source: Qt.resolvedUrl("../fonts/Rajdhani-Medium.ttf") }
    FontLoader { source: Qt.resolvedUrl("../fonts/Rajdhani-SemiBold.ttf") }
    FontLoader { source: Qt.resolvedUrl("../fonts/Rajdhani-Bold.ttf") }
}
