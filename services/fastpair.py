#!/usr/bin/env python3
"""Left, right and case battery of Google Fast Pair earbuds.

Bluetooth itself only has one battery level per device. Fast Pair earbuds send
all three over a channel of their own as soon as something connects to it.
Prints one JSON line per change: {"address": "...", "levels": [left, right, case]}
A level is null when unknown. levels is null once the earbuds are gone.

Format: https://developers.google.com/nearby/fast-pair/specifications/extensions/messagestream
"""
import ctypes
import json
import os
import signal

from gi.repository import Gio, GLib

UUID = "df21fe2c-2515-4fdb-8886-f12c4d67927c"
PATH = "/netrunner/fastpair"
PROFILE = """<node><interface name="org.bluez.Profile1">
<method name="Release"/>
<method name="NewConnection"><arg type="o" direction="in"/><arg type="h" direction="in"/><arg type="a{sv}" direction="in"/></method>
<method name="RequestDisconnection"><arg type="o" direction="in"/></method>
</interface></node>"""

ctypes.CDLL(None).prctl(1, signal.SIGTERM)  # stop together with the shell
bus = Gio.bus_get_sync(Gio.BusType.SYSTEM)
loop = GLib.MainLoop()
streams = {}  # device path -> open connection


def report(device, levels):
    address = device.rsplit("/dev_", 1)[1].replace("_", ":")
    print(json.dumps({"address": address, "levels": levels}), flush=True)


def close(device):
    fd = streams.pop(device, None)
    if fd is not None:
        os.close(fd)
        report(device, None)


def listen(device, fd):
    pending = b""

    def ready(_fd, _condition):
        nonlocal pending
        if streams.get(device) != fd:
            return False
        try:
            chunk = os.read(fd, 1024)
        except BlockingIOError:
            return True
        except OSError:
            chunk = b""
        if not chunk:
            close(device)
            return False
        pending += chunk
        # Message: group, code, length (2 bytes), data
        while len(pending) >= 4:
            end = 4 + int.from_bytes(pending[2:4], "big")
            if len(pending) < end:
                break
            kind, data, pending = pending[:2], pending[4:end], pending[end:]
            if kind == b"\x03\x03" and len(data) >= 3:
                # The top bit means charging, 127 means unknown
                levels = [b & 127 for b in data[:3]]
                report(device, [n if n <= 100 else None for n in levels])
        return True

    GLib.io_add_watch(fd, GLib.PRIORITY_DEFAULT, GLib.IO_IN | GLib.IO_HUP | GLib.IO_ERR, ready)


def on_call(_bus, _sender, _path, _interface, method, args, invocation):
    if method == "NewConnection":
        device, index, _ = args.unpack()
        close(device)
        fd = invocation.get_message().get_unix_fd_list().get(index)
        os.set_blocking(fd, False)
        streams[device] = fd
        listen(device, fd)
    elif method == "RequestDisconnection":
        close(args.unpack()[0])
    invocation.return_value(None)
    if method == "Release":
        loop.quit()


def ignore(source, result):
    try:
        source.call_finish(result)
    except GLib.Error:
        pass  # already connecting, or out of reach


bus.register_object(PATH, Gio.DBusNodeInfo.new_for_xml(PROFILE).interfaces[0], on_call, None, None)
options = {"Role": GLib.Variant("s", "client"), "AutoConnect": GLib.Variant("b", True)}
bus.call_sync("org.bluez", "/org/bluez", "org.bluez.ProfileManager1", "RegisterProfile",
              GLib.Variant("(osa{sv})", (PATH, UUID, options)), None, 0, -1)

# BlueZ handles earbuds that connect from now on. These are already here.
objects = bus.call_sync("org.bluez", "/", "org.freedesktop.DBus.ObjectManager", "GetManagedObjects",
                        None, None, 0, -1).unpack()[0]
for path, interfaces in objects.items():
    device = interfaces.get("org.bluez.Device1", {})
    if device.get("Connected") and UUID in device.get("UUIDs", []):
        bus.call("org.bluez", path, "org.bluez.Device1", "ConnectProfile",
                 GLib.Variant("(s)", (UUID,)), None, 0, -1, None, ignore)

loop.run()
