pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool ready: (sink?.ready ?? false) && sink.audio !== null
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false

    readonly property bool micReady: (source?.ready ?? false) && source.audio !== null
    readonly property real micVolume: micReady ? source.audio.volume : 0
    readonly property bool micMuted: micReady ? source.audio.muted : false

    // Output devices, and apps that are playing something
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isSink && n.isStream)

    readonly property var inputs: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    // Apps that are recording, without the mixer's own level meters
    readonly property var recorders: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && n.isStream && !/quickshell/i.test(n.name))

    function setDefault(node: PwNode): void {
        if (node.isSink) Pipewire.preferredDefaultAudioSink = node;
        else Pipewire.preferredDefaultAudioSource = node;
    }

    // Send an app to another device
    function move(stream: PwNode, device: PwNode): void {
        Quickshell.execDetached(["pw-metadata", String(stream.id), "target.object", device.properties["object.serial"], "Spa:Id"]);
    }

    function setNode(node: PwNode, v: real): void {
        if (!node?.audio) return;
        node.audio.muted = false;
        node.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleNode(node: PwNode): void {
        if (node?.audio) node.audio.muted = !node.audio.muted;
    }

    function setVolume(v: real): void {
        if (!ready) return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMute(): void {
        if (ready) sink.audio.muted = !sink.audio.muted;
    }

    function setMicVolume(v: real): void {
        if (!micReady) return;
        source.audio.muted = false;
        source.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMicMute(): void {
        if (micReady) source.audio.muted = !source.audio.muted;
    }

    // Volume is only readable on nodes that are tracked
    PwObjectTracker {
        objects: [root.sink, root.source].filter(n => n)
    }
}
