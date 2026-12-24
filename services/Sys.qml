pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// CPU, GPU, memory, temperature, disk, backlight and battery.
Singleton {
    id: root

    property real cpu: 0            // 0..1
    property real gpu: 0            // 0..1, amdgpu only
    readonly property bool hasGpu: _gpuPath !== ""
    property int gpuTemp: 0         // °C, 0 when no sensor was found
    property real vramUsed: 0       // GiB
    property real vramTotal: 0      // GiB, 0 when not reported
    property var threadLoad: ({})   // thread number -> 0..1
    property var coreThreads: []    // threads of each physical core, e.g. [[0, 1], [2, 3]]
    property string cpuModel: ""
    property real memUsed: 0        // GiB
    property real memTotal: 1       // GiB
    readonly property real mem: memUsed / memTotal
    property real swapUsed: 0       // GiB
    property real swapTotal: 0      // GiB, 0 without swap
    property int temp: 0            // °C, 0 when no sensor was found
    property real disk: 0           // 0..1, root filesystem

    property string backlight: ""
    property int brightnessRaw: 0
    property int brightnessMax: 0
    readonly property bool hasBacklight: backlight !== "" && brightnessMax > 0
    readonly property real brightness: hasBacklight ? brightnessRaw / brightnessMax : 0

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property UPowerDevice batteryCell: UPower.devices.values.find(d => d.ready && d.isLaptopBattery) ?? null
    readonly property bool hasBattery: (battery?.ready ?? false) && battery.isLaptopBattery
    readonly property real charge: hasBattery ? battery.percentage : 0
    readonly property bool charging: hasBattery && (battery.state === UPowerDeviceState.Charging
        || battery.state === UPowerDeviceState.FullyCharged
        || battery.state === UPowerDeviceState.PendingCharge)

    property string host: ""
    property string kernel: ""
    property real uptime: 0         // seconds

    property var _lastCpu: ({})
    property string _tempPath: ""
    property string _gpuPath: ""     // device folder
    property string _gpuTempPath: ""

    function setBrightness(value: real): void {
        const pct = Math.round(Math.max(0.01, Math.min(1, value)) * 100);
        Quickshell.execDetached(["brightnessctl", "-q", "set", pct + "%"]);
    }

    function duration(seconds: real): string {
        const h = Math.floor(seconds / 3600);
        const m = Math.floor(seconds % 3600 / 60);
        return h > 0 ? `${h}h ${m}m` : `${m}m`;
    }

    // Hibernation only counts as available if the saved session can be read
    // back. Swap on plain dm-crypt (no LUKS header) usually gets a new random
    // key each boot, so resuming from it would lose everything.
    property bool canHibernate: false
    Process {
        running: true
        command: ["sh", "-c", `
            busctl call org.freedesktop.login1 /org/freedesktop/login1 \
                org.freedesktop.login1.Manager CanHibernate | grep -q yes || exit 1
            for s in $(swapon --show=NAME --noheadings --raw); do
                [ -b "$s" ] || continue
                chain=$(lsblk -srno TYPE,FSTYPE "$s")
                case "$chain" in
                    *crypto_LUKS*) ;;
                    *crypt*) exit 1 ;;
                esac
            done`]
        onExited: code => root.canHibernate = code === 0
    }

    // Is there a power profile service? It may only start on first use
    property bool hasProfiles: false
    Process {
        running: true
        command: ["sh", "-c", "busctl --system list | grep -q org.freedesktop.UPower.PowerProfiles"]
        onExited: code => root.hasProfiles = code === 0
    }

    // Which threads share a core. The kernel writes "0-1" or "0,16"
    Process {
        running: true
        command: ["sh", "-c", "cat /sys/devices/system/cpu/cpu[0-9]*/topology/thread_siblings_list | sort -un; grep -m1 'model name' /proc/cpuinfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                root.cpuModel = (lines.find(l => l.startsWith("model name")) ?? "").replace(/^.*?:\s*/, "")
                    .replace(/\((R|TM)\)|^AMD |^Intel |\s+(w\/|with|\d+-Core|CPU).*$/g, "");
                root.coreThreads = lines.filter(l => /^\d/.test(l)).map(l => {
                    const threads = [];
                    for (const part of l.split(",")) {
                        const [first, last = first] = part.split("-").map(Number);
                        for (let i = first; i <= last; i++) threads.push(i);
                    }
                    return threads;
                });
            }
        }
    }

    // Hardware paths differ between machines, so look them up once
    Process {
        running: true
        command: ["sh", "-c", `
            for d in /sys/class/backlight/*; do
                [ -e "$d/brightness" ] && echo "backlight $d" && break
            done
            for h in /sys/class/hwmon/*; do
                case "$(cat "$h/name" 2>/dev/null)" in
                    k10temp|coretemp|zenpower) echo "temp $h/temp1_input"; break ;;
                esac
            done
            # With several GPUs, use the one with the most memory. That is the
            # graphics card rather than the one built into the processor.
            best=-1
            for d in /sys/class/drm/card[0-9]*/device; do
                [ -e "$d/gpu_busy_percent" ] || continue
                vram=$(cat "$d/mem_info_vram_total" 2>/dev/null || echo 0)
                [ "$vram" -gt "$best" ] && best=$vram && gpu=$d
            done
            [ -n "$gpu" ] && echo "gpu $gpu"
            for t in "$gpu"/hwmon/hwmon*/temp1_input; do
                [ -n "$gpu" ] && [ -e "$t" ] && echo "gputemp $t" && break
            done`]
        stdout: SplitParser {
            onRead: line => {
                const i = line.indexOf(" ");
                const path = line.slice(i + 1);
                switch (line.slice(0, i)) {
                case "backlight": root.backlight = path; break;
                case "temp": root._tempPath = path; break;
                case "gpu": root._gpuPath = path; break;
                case "gputemp": root._gpuTempPath = path; break;
                }
            }
        }
    }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            // First line is the whole CPU, then one line per thread
            const now = {};
            const load = {};
            for (const line of text().split("\n")) {
                if (!line.startsWith("cpu")) break;
                const [name, ...rest] = line.trim().split(/\s+/);
                const v = rest.slice(0, 8).map(Number);
                const total = v.reduce((a, b) => a + b, 0);
                const idle = v[3] + v[4];
                const last = root._lastCpu[name];
                now[name] = { total, idle };
                load[name.slice(3)] = last && total > last.total
                    ? Math.max(0, 1 - (idle - last.idle) / (total - last.total)) : 0;
            }
            root._lastCpu = now;
            root.cpu = load[""] ?? 0;
            root.threadLoad = load;
        }
    }

    FileView { path: "/proc/sys/kernel/hostname"; onLoaded: root.host = text().trim() }
    FileView { path: "/proc/sys/kernel/osrelease"; onLoaded: root.kernel = text().trim() }
    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: root.uptime = parseFloat(text())
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const t = text();
            const kib = key => Number(t.match(new RegExp(`^${key}:\\s+(\\d+)`, "m"))?.[1] ?? 0);
            const total = kib("MemTotal");
            if (total <= 0) return;
            root.memTotal = total / 1048576;
            root.swapTotal = kib("SwapTotal") / 1048576;
            root.swapUsed = (kib("SwapTotal") - kib("SwapFree")) / 1048576;
            root.memUsed = (total - kib("MemAvailable")) / 1048576;
        }
    }

    FileView {
        id: tempFile
        path: root._tempPath
        onLoaded: root.temp = Math.round(Number(text()) / 1000)
    }

    FileView {
        id: gpuFile
        path: root._gpuPath ? root._gpuPath + "/gpu_busy_percent" : ""
        onLoaded: root.gpu = Number(text()) / 100
    }

    FileView {
        id: gpuTempFile
        path: root._gpuTempPath
        onLoaded: root.gpuTemp = Math.round(Number(text()) / 1000)
    }

    FileView {
        id: vramFile
        path: root._gpuPath ? root._gpuPath + "/mem_info_vram_used" : ""
        onLoaded: root.vramUsed = Number(text()) / 1073741824
    }

    FileView {
        path: root._gpuPath ? root._gpuPath + "/mem_info_vram_total" : ""
        onLoaded: root.vramTotal = Number(text()) / 1073741824
    }

    FileView {
        path: root.backlight ? root.backlight + "/max_brightness" : ""
        onLoaded: root.brightnessMax = Number(text())
    }

    FileView {
        path: root.backlight ? root.backlight + "/brightness" : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.brightnessRaw = Number(text())
    }

    Process {
        id: df
        command: ["df", "--output=pcent", "/"]
        stdout: StdioCollector {
            onStreamFinished: root.disk = (parseInt(text.split("\n")[1]) || 0) / 100
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
            uptimeFile.reload();
            if (root._tempPath) tempFile.reload();
            if (root._gpuPath) {
                gpuFile.reload();
                vramFile.reload();
            }
            if (root._gpuTempPath) gpuTempFile.reload();
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: df.running = true
    }
}
