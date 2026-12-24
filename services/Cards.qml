pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Sound cards with their profiles and ports. Quickshell does not expose
// these, so they are read with pw-dump and changed with wpctl.
Singleton {
    id: root

    // [{ id, name, profile, profiles: [{ index, name, available }], routes, activeRoutes }]
    property var cards: []

    function refresh(): void {
        if (dump.running) again.restart();
        else dump.running = true;
    }

    function setProfile(card: int, index: int): void {
        Quickshell.execDetached(["wpctl", "set-profile", String(card), String(index)]);
        again.restart();
    }

    function setRoute(node: int, index: int): void {
        Quickshell.execDetached(["wpctl", "set-route", String(node), String(index)]);
        again.restart();
    }

    // Ports a device could use right now, e.g. line out or headphones
    function routesFor(node: var): var {
        const card = cards.find(c => c.id === Number(node?.properties["device.id"]));
        const dev = Number(node?.properties["card.profile.device"]);
        if (!card) return [];
        const direction = node.isSink ? "Output" : "Input";
        return card.routes.filter(r => r.direction === direction && r.devices.includes(dev) && r.profiles.includes(card.profile))
            .map(r => ({ index: r.index, name: r.description, available: r.available !== "no",
                active: card.activeRoutes.some(a => a.index === r.index && a.device === dev) }));
    }

    // "Play HiFi quality Music (Mic1, Speaker)" -> "Mic1, Speaker"
    function shorten(profile: var): string {
        return profile.description.match(/^Play .*\((.+)\)$/)?.[1]
            ?? profile.description.replace(/^Play (\S+) quality Music$/, "$1");
    }

    Timer { id: again; interval: 500; onTriggered: root.refresh() }

    Process {
        id: dump
        command: ["pw-dump"]
        stdout: StdioCollector {
            onStreamFinished: {
                let objects;
                try { objects = JSON.parse(text); } catch (e) { return; }
                root.cards = objects.filter(o => o.info?.props?.["media.class"] === "Audio/Device").map(o => {
                    const params = o.info.params ?? {};
                    return {
                        id: o.id,
                        name: o.info.props["device.description"] ?? o.info.props["device.name"],
                        profile: params.Profile?.[0]?.index ?? -1,
                        profiles: (params.EnumProfile ?? []).map(p => ({
                            index: p.index, name: root.shorten(p), available: p.available !== "no"
                        })),
                        routes: params.EnumRoute ?? [],
                        activeRoutes: params.Route ?? []
                    };
                });
            }
        }
    }
}
