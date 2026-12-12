#!/usr/bin/env bash
# Update the Proxmox host.
# Run as root on the host:  ./update.sh
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Run this script as root on the Proxmox host." >&2; exit 1; }

# Never wait for input: keep existing config files and give apt no stdin
# (matters when this script itself is piped in with `curl | bash`).
export DEBIAN_FRONTEND=noninteractive
apt_opts=(-y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

echo "=== Proxmox host update ==="
apt-get update </dev/null
apt-get "${apt_opts[@]}" full-upgrade </dev/null
apt-get -y autoremove </dev/null
apt-get -y autoclean </dev/null

# Newest kernel installed in /boot vs. the one currently running.
shopt -s nullglob
running=$(uname -r)
latest=$(printf '%s\n' /boot/vmlinuz-* | sed 's|.*/vmlinuz-||' | sort -V | tail -n 1)

echo
echo "Running kernel: $running"
echo
echo "Disk usage:"
df -h /
echo

if [[ -n $latest && $latest != "$running" ]]; then
    echo "A newer kernel ($latest) is installed - reboot the node to use it."
else
    echo "Update complete. No kernel change, reboot not required."
fi