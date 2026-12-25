pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import qs.config

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool on: adapter?.enabled ?? false
    readonly property bool searching: adapter?.discovering ?? false

    // Paired devices first. Unknown ones only while searching, and only if they
    // have a name, because most of what is in the air is anonymous.
    readonly property var devices: (adapter?.devices.values ?? [])
        .filter(d => d.paired || d === joining || d === failed || (searching && d.deviceName !== ""))
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || (a.paired ? a.name.localeCompare(b.name) : 0)) // new ones stay in the order they were found
    readonly property var connected: devices.filter(d => d.connected)

    property var joining: null    // device being paired
    property var failed: null     // last one that would not pair

    // Earbuds with a battery on each side: address -> [left, right, case]
    property var levels: ({})

    function parts(d: var): var {
        return (levels[d.address] ?? []).map((level, i) => ({ name: ["L", "R", "Case"][i], level }))
            .filter(p => p.level !== null);
    }

    // Needs python-gobject. Without it there is just the one level
    Process {
        running: root.connected.some(d => d.icon.startsWith("audio"))
        command: ["python3", Quickshell.shellPath("services/fastpair.py")]
        stdout: SplitParser {
            onRead: line => {
                const { address, levels } = JSON.parse(line);
                root.levels = Object.assign({}, root.levels, { [address]: levels ?? [] });
            }
        }
        onExited: root.levels = {}
    }

    function setOn(enable: bool): void {
        if (!adapter) return;
        if (enable && adapter.state === BluetoothAdapterState.Blocked)
            Quickshell.execDetached(["rfkill", "unblock", "bluetooth"]);
        adapter.enabled = enable;
    }

    function search(enable: bool): void {
        if (!on) return;
        failed = null;
        adapter.discovering = enable;
    }

    function use(d: var): void {
        if (d.connected) d.disconnect();
        else if (d.paired) d.connect();
        else pair(d);
    }

    function pair(d: var): void {
        if (joining) return;
        failed = null;
        joining = d;
        adapter.pairable = true; // or the pairing is forgotten right away
        giveUp.restart();
        // Keyboards and phones want a code typed or confirmed, which needs a terminal
        if (/^(input-keyboard|phone|computer)/.test(d.icon))
            Quickshell.execDetached([...Theme.terminal, "bluetoothctl", "--agent", "KeyboardDisplay", "pair", d.address]);
        else
            d.pair();
    }

    function finish(worked: bool): void {
        const d = joining;
        if (!d) return;
        joining = null;
        giveUp.stop();
        if (adapter) {
            adapter.pairable = false;
            if (searching) adapter.discovering = false;
        }
        if (worked) {
            d.trusted = true; // lets it reconnect by itself
            if (!d.connected) d.connect();
        } else {
            failed = d;
        }
    }

    Connections {
        target: root.joining
        function onPairedChanged() { if (root.joining?.paired) root.finish(true); }
        function onPairingChanged() { if (root.joining && !root.joining.pairing) settle.restart(); }
    }
    // "Paired" can arrive just after "no longer pairing"
    Timer { id: settle; interval: 500; onTriggered: if (root.joining && !root.joining.pairing) root.finish(root.joining.paired) }
    Timer { id: giveUp; interval: 60000; onTriggered: root.finish(false) }

    // Searching costs power and disturbs audio, so never leave it running
    Timer { interval: 30000; running: root.searching && root.joining === null; onTriggered: root.search(false) }
}
