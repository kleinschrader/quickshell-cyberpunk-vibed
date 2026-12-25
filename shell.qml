//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    // Full-screen dashboard, shown on workspaces without windows
    Variants {
        model: Quickshell.screens
        Desktop {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    Popups {}
    Osd {}
    Elevate {}

    // Panels exist only while open, so they always start fresh
    LazyLoader {
        active: Ui.open === "launcher"
        Launcher {}
    }
    LazyLoader {
        active: Ui.open === "deck"
        Deck {}
    }
    LazyLoader {
        active: Ui.open === "session"
        Session {}
    }

    LazyLoader {
        active: Ui.open === "mixer"
        Mixer {}
    }

    // qs ipc call ui toggle launcher|deck|session|mixer
    IpcHandler {
        target: "ui"
        function toggle(panel: string): void {
            if (["launcher", "deck", "session", "mixer"].includes(panel)) Ui.toggle(panel);
            else console.warn(`Unknown panel "${panel}". Use launcher, deck, session or mixer.`);
        }
        function close(): void { Ui.close(); }
    }
}
