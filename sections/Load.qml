pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

// Clusters for CPU and GPU, then memory, disk and battery time.
ColumnLayout {
    id: root
    property bool big: false
    spacing: big ? 14 : 6

    ColumnLayout {
        Layout.fillWidth: true
        spacing: root.big ? 2 : 0
        Gauge { big: root.big; label: "CPU"; value: Sys.cpu; reading: Math.round(Sys.cpu * 100) + "%" }
        Callout {
            id: cpuInfo
            big: root.big
            visible: Sys.temp > 0
            Readout { label: "Temp"; value: Sys.temp + " °C"; hot: Sys.temp >= 85; textSize: cpuInfo.textSize }
        }
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: root.big ? 2 : 0
        visible: Sys.hasGpu
        Gauge { big: root.big; label: "GPU"; value: Sys.gpu; reading: Math.round(Sys.gpu * 100) + "%" }
        Callout {
            id: gpuInfo
            big: root.big
            visible: Sys.gpuTemp > 0 || Sys.vramTotal > 0
            Readout { visible: Sys.gpuTemp > 0; label: "Temp"; value: Sys.gpuTemp + " °C"; hot: Sys.gpuTemp >= 85; textSize: gpuInfo.textSize }
            Readout {
                visible: Sys.vramTotal > 0
                label: "VRAM"
                value: `${Sys.vramUsed.toFixed(1)} / ${Math.round(Sys.vramTotal)} G`
                hot: Sys.vramUsed >= Sys.vramTotal * 0.9
                textSize: gpuInfo.textSize
            }
        }
    }
    Gauge { big: root.big; label: "RAM"; value: Sys.mem; reading: `${Sys.memUsed.toFixed(1)} / ${Math.round(Sys.memTotal)} G` }
    Gauge {
        big: root.big
        visible: Sys.swapTotal > 0
        label: "Swap"
        value: Sys.swapTotal > 0 ? Sys.swapUsed / Sys.swapTotal : 0
        reading: `${Sys.swapUsed.toFixed(1)} / ${Math.round(Sys.swapTotal)} G`
    }
    Gauge { big: root.big; label: "Root"; value: Sys.disk; reading: Math.round(Sys.disk * 100) + "%" }

    Label {
        readonly property real seconds: Sys.charging ? Sys.battery?.timeToFull ?? 0 : Sys.battery?.timeToEmpty ?? 0
        visible: Sys.hasBattery && seconds > 0
        font.pixelSize: root.big ? 20 : 16
        text: Sys.charging ? `Battery full in ${Sys.duration(seconds)}` : `${Sys.duration(seconds)} of battery left`
    }
}
