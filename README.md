<div align="center">

# Proxmox Scripts

**Small, focused scripts for everyday Proxmox administration.**

![Proxmox VE](https://img.shields.io/badge/Proxmox-VE-E57000?logo=proxmox&logoColor=white)
![Shell](https://img.shields.io/badge/Bash-scripts-4EAA25?logo=gnubash&logoColor=white)

</div>

> [!WARNING]
> Run these scripts as `root` on the Proxmox host. Review a script and take backups before running it on a production system.

## Contents

- [Scripts](#-scripts)
- [Maintenance](#-maintenance)
  - [Update the host](#update-the-host)
  - [Update running LXC containers](#update-running-lxc-containers)
- [Before you run a script](#-before-you-run-a-script)
- [Roadmap](#-roadmap)

## Scripts

| Script | Category | What it does |
| --- | --- | --- |
| [`update.sh`](scripts/update.sh) | Maintenance | Updates the Proxmox host and cleans up unused packages |
| [`CTupdate.sh`](scripts/CTupdate.sh) | Maintenance | Updates every running LXC container |
| [`aliases.sh`](scripts/aliases.sh) | Setup | Adds the `update` and `CTupdate` shortcuts |

## 🔧 Maintenance

### Update the host

Upgrades packages, removes unused dependencies, then shows the running kernel and root-disk usage and recommends a reboot.

```bash
curl -fsSL https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/update.sh | bash
```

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
- Does **not** reboot anything. Reboot containers yourself when needed (`pct reboot <id>`).

```bash
curl -fsSL https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/CTupdate.sh | bash
```

## Shortcuts
 
Install the shortcuts once, then update by name.
 
```bash
curl -fsSL https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/aliases.sh | bash
source ~/.bashrc
```
 
| Command | Runs |
| --- | --- |
| `update` | the [host update](#update-the-host) |
| `CTupdate` | the [container update](#update-running-lxc-containers) |
 
- The aliases go into root's `~/.bashrc`. Running the installer again just refreshes them.
- Each shortcut downloads the current script from GitHub every time you use it.
- To remove them, delete the block between the `# >>> proxmox scripts aliases >>>` and `# <<< proxmox scripts aliases <<<` lines in `~/.bashrc`.
 
<details>

<summary>Prefer to read the script before running it?</summary>

```bash
curl -fsSLO https://raw.githubusercontent.com/dev-krzyy/proxmox/main/scripts/CTupdate.sh
less CTupdate.sh
bash CTupdate.sh
```

</details>

## Before you run a script

- Backups are current and there is enough free disk space.
- You have read the script, especially when piping `curl` into `bash`.
- You check the output for failures. The container script exits with an error if any container update fails.
- You reboot the host after host updates that install a new kernel or other core components.

