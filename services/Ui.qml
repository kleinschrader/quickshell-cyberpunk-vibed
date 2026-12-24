pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Which panel is open, and small helpers shared by the modules.
Singleton {
    id: root

    // "", "launcher", "deck", "session" or "mixer". Only one at a time.
    property string open: ""
    property int mixerTab: 0

    readonly property ShellScreen screen: {
        const name = Hyprland.focusedMonitor?.name;
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0] ?? null;
    }

    function toggle(panel: string): void {
        open = open === panel ? "" : panel;
    }

    function close(): void {
        open = "";
    }

    function focusWorkspace(id: int): void {
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = ${id} })` : `workspace ${id}`);
    }
}
