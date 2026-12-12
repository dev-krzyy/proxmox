#!/usr/bin/env bash
# Add `update` and `CTupdate` shortcuts to root's ~/.bashrc on the Proxmox host.
# Safe to re-run: it replaces its own block instead of adding a second one.
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Run this script as root on the Proxmox host." >&2; exit 1; }

rc="$HOME/.bashrc"
base="https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts"
begin="# >>> proxmox scripts aliases >>>"
end="# <<< proxmox scripts aliases <<<"

touch "$rc"

# Remove an earlier copy of the block, and make sure the file ends in a newline.
sed -i "/^$begin\$/,/^$end\$/d" "$rc"
if [[ -s $rc && -n $(tail -c 1 "$rc") ]]; then echo >> "$rc"; fi

cat >> "$rc" <<EOF
$begin
alias update='curl -fsSL $base/update.sh | bash'
alias CTupdate='curl -fsSL $base/CTupdate.sh | bash'
$end
EOF

echo "Added to $rc:"
echo "  update    - update the Proxmox host"
echo "  CTupdate  - update all running LXC containers"
echo
echo "Run 'source ~/.bashrc' or log in again to start using them."
