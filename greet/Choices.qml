import QtQuick
import Quickshell
import Quickshell.Io

// What the greeter can offer: Wayland sessions and people with a login shell.
Scope {
    id: root

    property var sessions: []    // [{ name, command }]
    property var users: []       // [name]

    // Prefer plain Hyprland, since that's what this shell is made for
    readonly property int preferredSession: Math.max(0, sessions.findIndex(s => s.name === "Hyprland"))

    Process {
        running: true
        // One "Name<TAB>Exec" line per session file, skipping hidden ones
        command: ["sh", "-c", `
            for f in /usr/share/wayland-sessions/*.desktop; do
                awk -F= '
                    /^\\[/ { d = ($0 == "[Desktop Entry]") }
                    d && $1 == "Name" && !n { n = substr($0, 6) }
                    d && $1 == "Exec" && !e { e = substr($0, 6) }
                    d && ($1 == "Hidden" || $1 == "NoDisplay") && $2 == "true" { h = 1 }
                    END { if (n && e && !h) print n "\\t" e }
                ' "$f"
            done`]
        stdout: StdioCollector {
            onStreamFinished: root.sessions = text.split("\n").filter(l => l.includes("\t")).map(l => {
                const [name, exec] = l.split("\t");
                // Drop desktop-entry field codes like %U, then split into arguments
                return { name, command: exec.replace(/%[a-zA-Z]/g, "").trim().split(/\s+/) };
            })
        }
    }

    FileView {
        path: "/etc/passwd"
        onLoaded: root.users = text().split("\n").map(l => l.split(":")).filter(f => {
            const uid = Number(f[2]);
            return f.length >= 7 && uid >= 1000 && uid < 60000 && !/(nologin|false)$/.test(f[6]);
        }).map(f => f[0])
    }
}
