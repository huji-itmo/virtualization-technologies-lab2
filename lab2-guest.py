#!/usr/bin/env python3
"""Run a diagnostic command in lab2-ubuntu via its QEMU guest agent."""
import base64
import json
from pathlib import Path
import shlex
import subprocess
import sys
import time


def agent(request):
    if "--fedora" in sys.argv:
        command = "sudo -u vboxuser env XDG_RUNTIME_DIR=/run/user/1000 " + shlex.join([
            "virsh", "-c", "qemu:///session", "qemu-agent-command", "fedora-unkno", json.dumps(request),
        ])
        result = subprocess.run(
            [sys.executable, str(Path(__file__).resolve()), command],
            check=True, capture_output=True, text=True,
        )
        return json.loads(result.stdout)["return"]
    result = subprocess.run(
        ["virsh", "-c", "qemu:///session", "qemu-agent-command", "lab2-ubuntu", json.dumps(request)],
        capture_output=True, text=True,
    )
    if result.returncode:
        raise SystemExit(result.stderr.strip() or "QEMU guest agent command failed")
    return json.loads(result.stdout)["return"]


if __name__ == "__main__":
    nested = "--fedora" in sys.argv
    if nested:
        sys.argv.remove("--fedora")
        sys.argv.append("--fedora")
    if len(sys.argv) != (3 if nested else 2):
        raise SystemExit("Usage: python3 lab2-guest.py [--fedora] 'shell command'")
    process = agent({"execute": "guest-exec", "arguments": {
        "path": "/bin/bash", "arg": ["-c", sys.argv[1]], "capture-output": True,
    }})
    deadline = time.monotonic() + 180
    while time.monotonic() < deadline:
        status = agent({"execute": "guest-exec-status", "arguments": {"pid": process["pid"]}})
        if status.get("exited"):
            for key, stream in [("out-data", sys.stdout), ("err-data", sys.stderr)]:
                if key in status:
                    stream.write(base64.b64decode(status[key]).decode(errors="replace"))
            raise SystemExit(status.get("exitcode", 1))
        time.sleep(1)
    raise SystemExit(f"Guest command still running: PID {process['pid']}")
