# Home Server Setup

Ubuntu Server 26.04 LTS in a Proxmox VM.

## 1. VM Specs

| Setting         | Value                                                |
| --------------- | ---------------------------------------------------- |
| vCPU            | 2                                                    |
| RAM             | 4-8 GB                                               |
| Disk            | 64-128 GB, VirtIO SCSI, Discard on, SSD emulation on |
| Network         | VirtIO, bridge `vmbr0`                               |
| Machine / BIOS  | Default / OVMF (UEFI), **Pre-Enroll keys: off**      |
| SCSI controller | VirtIO SCSI single                                   |
| QEMU Agent      | enabled                                              |

## 2. Create VM

| Tab     | Setting                                                                                  |
| ------- | ---------------------------------------------------------------------------------------- |
| General | Name `server`                                                                            |
| OS      | Ubuntu ISO, Type Linux                                                                   |
| System  | Default, OVMF, EFI disk (Pre-Enroll keys **off**), VirtIO SCSI single, **Qemu Agent on** |
| Disks   | SCSI, 64-128 GB, Discard on, SSD emulation on, IO thread on                              |
| CPU     | 2 cores                                                                                  |
| Memory  | 4096-8192 MB                                                                             |
| Network | `vmbr0`, VirtIO                                                                          |

Do not start after creation. Check _Hardware_, then start.

## 3. Ubuntu Installer

| Step           | Value                                                         |
| -------------- | ------------------------------------------------------------- |
| Language       | English                                                       |
| Keyboard       | German                                                        |
| Type           | Ubuntu Server (not minimized)                                 |
| Network        | DHCP                                                          |
| Storage        | Entire disk, LVM on. Extend `ubuntu-lv` to the full size      |
| Hostname       | `server`                                                      |
| Username       | your user (lowercase)                                         |
| Password       | 16+ characters                                                |
| SSH            | **Install OpenSSH server**, import SSH key (e.g. from GitHub) |
| Featured snaps | none                                                          |

After the reboot: press Enter if prompted to remove the medium, then in Proxmox set _Hardware → CD/DVD → Do not use any media_.

## 4. Base Configuration

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y qemu-guest-agent unattended-upgrades
sudo systemctl enable --now qemu-guest-agent
sudo timedatectl set-timezone Europe/Berlin
```

Firewall:

```bash
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 2222/tcp   # Forgejo SSH
sudo ufw enable
```
