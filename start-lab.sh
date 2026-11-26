#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ $(LC_ALL=C virsh -c qemu:///session domstate lab2-ubuntu) != running ]]; then
    virsh -c qemu:///session start lab2-ubuntu
fi
ready=false
for ((attempt=0; attempt<60; attempt++)); do
    if virsh -c qemu:///session qemu-agent-command lab2-ubuntu '{"execute":"guest-ping"}' >/dev/null 2>&1; then
        ready=true
        break
    fi
    sleep 2
done
if [[ $ready != true ]]; then
    echo 'Ubuntu guest agent did not become ready; inspect its console in virt-manager.' >&2
    exit 1
fi
python3 lab2-guest.py 'sudo -u vboxuser env XDG_RUNTIME_DIR=/run/user/1000 bash -c '\''if [[ $(LC_ALL=C virsh -c qemu:///session domstate fedora-unkno) != running ]]; then virsh -c qemu:///session start fedora-unkno; fi'\'''
GDK_BACKEND=wayland virt-manager --connect qemu:///session --show-domain-console lab2-ubuntu
