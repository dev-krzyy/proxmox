#!/usr/bin/env bash
# Update all running LXC containers on a Proxmox host.
# Run as root on the host:  ./update-lxc.sh
set -uo pipefail

[[ $EUID -eq 0 ]] || { echo "Run this script as root on the Proxmox host." >&2; exit 1; }
command -v pct >/dev/null || { echo "pct not found - is this a Proxmox host?" >&2; exit 1; }

# Runs inside each container (plain sh, so it also works on Alpine).
update_script='
set -e
if command -v apt-get >/dev/null; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold full-upgrade
    apt-get -y autoremove
    apt-get -y autoclean
elif command -v apk >/dev/null; then
    apk update
    apk upgrade
elif command -v dnf >/dev/null; then
    dnf -y upgrade
elif command -v yum >/dev/null; then
    yum -y update
elif command -v pacman >/dev/null; then
    pacman -Syu --noconfirm
else
    echo "No supported package manager found." >&2
    exit 2
fi
# Pi-hole is not covered by apt, so update it too if it is installed.
if command -v pihole >/dev/null; then pihole -up; fi
'

ok=()
failed=()

# Running containers only; the name is always the last column of `pct list`.
while read -r id name; do
    echo "=== CT $id ($name): updating ==="
    if pct exec "$id" -- sh -c "$update_script" </dev/null; then
        ok+=("$id")
    else
        failed+=("$id")
        echo "=== CT $id ($name): FAILED ===" >&2
    fi
done < <(pct list | awk 'NR > 1 && $2 == "running" { print $1, $NF }')

echo
echo "Updated: ${ok[*]:-none}"
if [[ ${#failed[@]} -gt 0 ]]; then
    echo "Failed:  ${failed[*]}" >&2
    exit 1
fi
