#!/usr/bin/env python3
"""Run a command in installed Fedora over SSH, through Ubuntu."""
import argparse
import os
import shlex
import subprocess

parser = argparse.ArgumentParser()
parser.add_argument('--sudo', action='store_true')
parser.add_argument('--host', default='127.0.0.1', help='Address reachable from Ubuntu')
parser.add_argument('--port', default=12224, type=int)
parser.add_argument('command')
args = parser.parse_args()
remote = ['bash', '-c', args.command]
password = None
if args.sudo:
    password = os.environ.get('LAB2_SUDO_PASSWORD')
    if password is None:
        parser.error('--sudo requires LAB2_SUDO_PASSWORD in the environment')
    remote = ['sudo', '-S', '-p', '', *remote]
result = subprocess.run([
    'ssh', '-J', 'vboxuser@127.0.0.1:12223', '-p', str(args.port),
    '-o', 'BatchMode=yes', '-o', 'StrictHostKeyChecking=accept-new', '-o', 'ConnectTimeout=10',
    f'vboxuser@{args.host}', shlex.join(remote),
], input=(password + '\n') if password is not None else None, text=True)
raise SystemExit(result.returncode)
