<div align="center">

# Proxmox Scripts

**Small, focused scripts for everyday Proxmox administration.**

![Proxmox VE](https://img.shields.io/badge/Proxmox-VE-E57000?logo=proxmox&logoColor=white)
![Shell](https://img.shields.io/badge/Bash-scripts-4EAA25?logo=gnubash&logoColor=white)

</div>

> [!WARNING]
> Run these scripts as `root` on the Proxmox host. Review a script and take backups before running it on a production system.

## Scripts
### To use:
Update LXCs
```bash
curl -fsSL https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/CTupdate.sh | bash
```

Update host
```bash
curl -fsSL https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/update.sh | bash
```
Install the [shortcuts](#shortcuts) once, then update by name.
 
```bash
curl -fsSL https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/aliases.sh | bash
```

## Files

| Script | Category | What it does |
| --- | --- | --- |
| [`update.sh`](scripts/update.sh) | Maintenance | Updates the Proxmox host and cleans up unused packages |
| [`CTupdate.sh`](scripts/CTupdate.sh) | Maintenance | Updates every running LXC container |
| [`aliases.sh`](scripts/aliases.sh) | Setup | Adds the `update` and `CTupdate` shortcuts |

## 🔧 Maintenance

### Update the host

Upgrades packages, removes unused dependencies, then shows the running kernel and root-disk usage and recommends a reboot.

### Update running LXC containers

Goes through every **running** container and upgrades it with whichever package manager it uses. Stopped containers are skipped.

| Distro family | Package manager |
| --- | --- |
| Debian / Ubuntu | APT |
| Alpine | APK |
| Fedora / RHEL family | DNF / YUM |
| Arch | Pacman |

- Fully non-interactive: APT keeps existing config files, so nothing waits for input.
- Pi-hole is updated too, but only in containers where it is installed.
- One failing container does not stop the rest.
- Prints a summary of updated and failed containers at the end.
- Does **not** reboot anything. Reboot containers yourself when needed (`pct reboot <id>`) or (`reboot` on host).

## Shortcuts
 
| Command | Runs |
| --- | --- |
| `update` | the [host update](#scripts) |
| `CTupdate` | the [container update](#scripts) |
 
- The aliases go into root's `~/.bashrc`. Running the installer again just refreshes them.
- Each shortcut downloads the current script from GitHub every time you use it.
- To remove them, delete the block between the `# >>> proxmox scripts aliases >>>` and `# <<< proxmox scripts aliases <<<` lines in `~/.bashrc`.
 
<details>

<summary>Prefer to read the script before running it?</summary>

```bash
curl -fsSLO https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/update.sh
less update.sh
bash update.sh
```

</details>
