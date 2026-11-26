#!/usr/bin/env python3
"""Run as vboxuser in Ubuntu with Fedora stopped and its boot files extracted."""
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

virsh = ["virsh", "-c", "qemu:///session"]
xml = subprocess.check_output(virsh + ["dumpxml", "fedora-unkno"], text=True)
backup = Path.home() / "fedora-before-direct-boot.xml"
if not backup.exists():
    backup.write_text(xml)
root = ET.fromstring(xml)
root.set("type", "kvm")
for tag in ["memory", "currentMemory"]:
    root.find(tag).text = str(4 * 1024 * 1024)
root.find("vcpu").text = "8"
root.find("cpu").set("mode", "host-passthrough")
os = root.find("os")
for tag, value in {
    "kernel": str(Path.home() / "boot/fedora/linux"),
    "initrd": str(Path.home() / "boot/fedora/initrd"),
    "cmdline": "root=live:CDLABEL=Fedora-KDE-Live-44 rd.live.image no-kvmapf console=tty0 console=ttyS0,115200n8",
}.items():
    element = os.find(tag)
    if element is None:
        element = ET.SubElement(os, tag)
    element.text = value
serial = root.find("devices/serial")
log = serial.find("log")
if log is None:
    log = ET.SubElement(serial, "log")
log.attrib.update(file=str(Path.home() / "fedora-serial.log"), append="on")
path = Path.home() / "fedora-kvm.xml"
ET.ElementTree(root).write(path)
subprocess.run(virsh + ["define", str(path)], check=True)
