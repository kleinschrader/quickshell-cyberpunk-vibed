pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property bool wifiEnabled: Networking.wifiEnabled

    readonly property var networks: wifi ? [...wifi.networks.values].sort((a, b) =>
        (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength)) : []
    readonly property var active: networks.find(n => n.connected) ?? null

    readonly property bool online: wired || active !== null
    readonly property string label: wired ? "Wired" : active ? active.name : wifiEnabled ? "Offline" : "Wi-Fi off"

    // How many visible network lists want fresh results
    property int scanners: 0

    Binding {
        target: root.wifi
        property: "scannerEnabled"
        value: root.scanners > 0
        when: root.wifi !== null
    }

    function setWifi(on: bool): void {
        Networking.wifiEnabled = on;
    }

    function isOpen(network: var): bool {
        return network.security === WifiSecurityType.Open || network.security === WifiSecurityType.Owe;
    }

    function takesPassword(network: var): bool {
        return [WifiSecurityType.Wpa2Psk, WifiSecurityType.WpaPsk, WifiSecurityType.Sae].includes(network.security);
    }
}
