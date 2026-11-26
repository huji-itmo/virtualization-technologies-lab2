#!/usr/bin/env python3
"""Run a PowerShell command through the lab2-win10 QEMU guest agent."""
import base64
import json
import subprocess
import sys
import time


def agent(request):
    result = subprocess.run([
        'virsh', '-c', 'qemu:///session', 'qemu-agent-command', 'lab2-win10', json.dumps(request),
    ], capture_output=True, text=True)
    if result.returncode:
        raise SystemExit(result.stderr.strip())
    return json.loads(result.stdout)['return']


if len(sys.argv) != 2:
    raise SystemExit("Usage: python3 lab2-win10.py 'PowerShell command'")
command = "$ProgressPreference='SilentlyContinue'; $ErrorActionPreference='Stop'; [Console]::OutputEncoding=[System.Text.Encoding]::UTF8; " + sys.argv[1]
encoded = base64.b64encode(command.encode('utf-16-le')).decode()
process = agent({'execute': 'guest-exec', 'arguments': {
    'path': r'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe',
    'arg': ['-NoLogo', '-NoProfile', '-NonInteractive', '-EncodedCommand', encoded],
    'capture-output': True,
}})
deadline = time.monotonic() + 180
while time.monotonic() < deadline:
    status = agent({'execute': 'guest-exec-status', 'arguments': {'pid': process['pid']}})
    if status.get('exited'):
        for key, stream in [('out-data', sys.stdout), ('err-data', sys.stderr)]:
            if key in status:
                stream.write(base64.b64decode(status[key]).decode('utf-8', errors='replace'))
        raise SystemExit(status.get('exitcode', 1))
    time.sleep(1)
raise SystemExit(f"PowerShell process still running: PID {process['pid']}")
