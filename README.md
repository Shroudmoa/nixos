# bloated and slow nixos config (dont use!! + viruses as desert baked in btw)

check the pkgs first and delete the ones that u dont want + eather change the username (moa) to ur username in the dotfiles or just make a moa user + password to check the setup out and then change  "moa" to ur username. 

## Usage

```sh
cd ~
git clone https://github.com/Shroudmoa/nixos myNixOS
sudo nixos-rebuild switch --flake ~/myNixOS#myMachine
```

Also checkout

![nixava](https://img.shields.io/badge/GitHub-nixava-181717?style=for-the-badge&logo=github)

https://github.com/Shroudmoa/nixava

-------------------------------------------------------------------------------------------

A small flake with three hosts — `pc`, `lap`, `ser` — built from standard NixOS
modules. Each host is just two files: `configuration.nix` (settings) and
`hardware-configuration.nix` (plain `nixos-generate-config` output). 


Users are `admin`, `vm`, `moa` on every host. Dotfiles live in one tree
(`home/files/`) and are shared by all users through `home/default.nix`; desktop
extras (DMS, Spicetify, Zen, GUI packages) are added only for `moa` on `pc`/`lap`.

## Layout

```
flake.nix                       # inputs + mkHost + nixosConfigurations
hosts/
  common.nix                    # shared base: nix, locale, bootloader, SSH, users, home-manager
  desktop.nix                   # shared desktop: niri, GNOME, oxwm, pipewire, docker/libvirtd
  niri.nix                      # niri compositor
  oxwm-monitors.sh              # RandR layout script for oxwm
  oxwm-wallpaper.sh             # feh wallpaper from ~/main/github/wallpapers/walls/
  pc/{configuration,hardware-configuration}.nix
  lap/{configuration,hardware-configuration}.nix
  ser/{configuration,hardware-configuration}.nix
home/
  default.nix                   # shared home-manager config (links home/files -> ~/.config)
  desktop.nix                   # desktop-only home-manager add-on for moa
  files/                        # dotfiles (mirrors ~/.config)
  niri-dms/, dms-seed/          # seeds for files DMS rewrites at runtime
```

## Hosts

| Flake target | Hostname | Base | Notes |
| --- | --- | --- | --- |
| `.#pc` | `nixosbtw` | desktop | Two-GPU Xorg config, OpenVPN, custom DNS, firewall off |
| `.#lap` | `nixoslaptop` | desktop | Lid suspend, Bluetooth tweaks, no Ollama/Firefox |
| `.#ser` | `ser` | headless | DHCP, SSH only, firewall allows port 22, no GUI |


## Users and SSH

`hosts/common.nix` defines `admin` (wheel/sudo), `vm` (unprivileged) and `moa`
(wheel + NetworkManager + docker + libvirtd). All three get the same **public**
SSH keys from the Shroudmoa GitHub account; `ser` disables SSH password auth.
Replace `sshKeys` in `hosts/common.nix` with your own public key before
installing on a real machine. No private keys or secrets are in this repo.

---------------------------------------------------------------------------------------

## Install from the NixOS minimal ISO (UEFI)

Example uses `/dev/sda` for a blank disk with an EFI partition at `/mnt/boot`.
**Replace `/dev/sda` with your actual disk** (`lsblk` first) — the next commands
erase it.

```sh
# 0. Boot ISO, check UEFI and network
ls /sys/firmware/efi/efivars
timedatectl set-ntp true
ip link

# 1. Partition (GPT: 512 MiB ESP + rest ext4) and mount
parted /dev/sda -- mklabel gpt
parted /dev/sda -- mkpart ESP fat32 1MiB 513MiB
parted /dev/sda -- set 1 esp on
parted /dev/sda -- mkpart primary ext4 513MiB 100%

mkfs.vfat -F32 -n BOOT /dev/sda1
mkfs.ext4 -L NIXOS /dev/sda2
mount /dev/disk/by-label/NIXOS /mnt
mkdir -p /mnt/boot
mount /dev/disk/by-label/BOOT /mnt/boot

# Optional swapfile
dd if=/dev/zero of=/mnt/swapfile bs=1M count=4096 status=progress
chmod 600 /mnt/swapfile && mkswap /mnt/swapfile && swapon /mnt/swapfile

# 2. Generate this machine's hardware config
nixos-generate-config --root /mnt

# 3. Clone this repo and replace the host's hardware-configuration.nix
nix-shell -p git                     # only if git is missing on the ISO
git clone https://github.com/Shroudmoa/nixos.git /tmp/nixos
cd /tmp/nixos
cp /mnt/etc/nixos/hardware-configuration.nix hosts/ser/hardware-configuration.nix
# Edit hosts/common.nix (SSH keys) and hosts/ser/configuration.nix (hostname) if needed.

# 4. Install
nixos-install --flake .#ser          # set a root password when prompted
umount -R /mnt
reboot                               # eject the ISO
```

Use `.#lap` or `.#pc` instead of `.#ser` for a desktop, and copy the generated
hardware file into `hosts/lap/` or `hosts/pc/` accordingly. On slow machines add
`--max-jobs 1 --cores 2` to `nixos-install`.

For **BIOS / Hyper-V Gen 1** (no UEFI), systemd-boot will not work. Use grub
instead: create a 1 MiB `bios_grub` partition plus an ext4 root, no `/mnt/boot`
mount, and set in the host's `configuration.nix`:

```nix
boot.loader.systemd-boot.enable = lib.mkForce false;
boot.loader.efi.canTouchEfiVariables = lib.mkForce false;
boot.loader.grub = {
  enable = true;
  efiSupport = false;
  device = "/dev/sda";               # whole target disk, not a partition
};
```

On Hyper-V Gen 2, disable Secure Boot and, if EFI variables are read-only, set
`boot.loader.efi.canTouchEfiVariables = false;`.

## Add a host

1. `mkdir -p hosts/<name>`
2. Copy a `configuration.nix` from an existing host and adjust its settings
   (`networking.hostName`, etc.).
3. Copy the target machine's `hardware-configuration.nix` from
   `nixos-generate-config --root /mnt` (no wrapper needed).
4. Add one line to `nixosConfigurations` in `flake.nix`:

```nix
ser2 = mkHost "ser2";
```

Then install with `nixos-install --flake .#ser2`.

## oxwm fork

`pkgs.oxwm` on desktop hosts is built from our fork
[`Shroudmoa/oxwm`](https://github.com/Shroudmoa/oxwm) (`master`: upstream
`v0.12.0` + focus fixes — following a window sent to another monitor, and
skipping non-focusable clients when choosing focus). The fork is pinned as the
`oxwm-fork` input in `flake.nix`; update it with `nix flake update oxwm-fork`.
`hosts/oxwm-monitors.sh` remembers the physical left-to-right monitor order by
EDID serial in `~/.config/oxwm/monitor-order`, so shuffled connector names after
a reboot don't scramble the desktop. Run `bash hosts/oxwm-monitors.sh --setup`
once (or after changing monitors) to pick the order; it's applied automatically
before oxwm starts. The feh wallpaper is in `hosts/oxwm-wallpaper.sh`. niri is
configured independently.

## Everyday commands

Run from a clone of this repo on the installed machine:

```sh
# Rebuild and switch to this host's config
sudo nixos-rebuild switch --flake .#ser

# Update inputs first, then rebuild
nix flake update
sudo nixos-rebuild switch --flake .#ser

# Check the flake without building
nix flake check --no-build

# List available hosts
nix flake show

# Boot into the previous generation (recovery)
sudo nixos-rebuild boot --rollback

# Garbage collection (also runs weekly via nix.gc)
sudo nix-collect-garbage -d

# First login on a fresh server: set a password for sudo
passwd admin
```

On the installed machine, `/etc/nixos/configuration.nix` written by
`nixos-install` is only a stub; always rebuild from the cloned repo with
`--flake .#<host>`.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `cannot find nixosConfigurations.<name>` | Check the name in `flake.nix` and run `nix flake show`. |
| `Waiting for root device /dev/disk/by-uuid/...` | Wrong UUID in `hardware-configuration.nix`, or missing disk driver in `boot.initrd.availableKernelModules` (add `virtio_blk`, `hv_storvsc`, `nvme`, etc.). |
| Boots back into ISO / "No bootable device" | BIOS mode with systemd-boot, or ESP not mounted at `/mnt/boot`. Use the grub override above. |
| Input fetch / TLS errors during install | `timedatectl set-ntp true`, verify `curl -I https://github.com`. |
| Cannot SSH after reboot | The public keys in `hosts/common.nix` are not yours; replace them and rebuild, or log in at the console as root. |
| `nixos-rebuild` lock warning | `rm -f /run/nixos/switch-to-configuration.lock`, then retry. |
