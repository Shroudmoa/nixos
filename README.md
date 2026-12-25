# nixos

One flake, three hosts: `pc`, `lap` (laptop), `ser` (headless server). More
hosts (`ser2`, `ser3`, `pc2`, ...) are one entry in `modules/hosts/registry.nix`.

## Usage

```sh
sudo nixos-rebuild switch --flake .#pc
sudo nixos-rebuild switch --flake .#lap
sudo nixos-rebuild switch --flake .#ser
```

Old names still work: `#laptop` → `lap`, `#server` → `ser`, `#myMachine` → `pc`.

For a from-scratch install from the minimal ISO (partitioning, `lsblk`,
generating `hardware.nix`, adding a host for new hardware, UEFI vs BIOS/Gen 1),
see [installation.md](installation.md).

On a slow machine: append `--max-jobs 1 --cores 2`.

## Users

Three users exist on the headless hosts and are defined once each:

| user   | role                          | defined in                  |
| ------ | ----------------------------- | --------------------------- |
| `admin`| admin (sudo via `wheel`)      | `modules/users/admin.nix`   |
| `vm`   | low-privilege VM/service user | `modules/users/vm.nix`      |
| `moa`  | desktop power-user            | `modules/users/moa.nix`     |

Desktop hosts (`pc`, `lap`) only enable `moa`. Server hosts enable all three.
SSH keys (public only) live in `modules/hosts/ser/configuration.nix`.

## Layout

```
flake.nix                       # inputs + flake-parts entry point (import-tree ./modules)
modules/
  parts.nix                     # supported systems
  common.nix                    # shared desktop base (no users hardcoded)
  users/
    admin.nix                   # user "admin"
    vm.nix                      # user "vm"
    moa.nix                     # user "moa"
  profiles/
    desktop.nix                 # niri + GNOME/X11, pipewire, printing, TeamViewer
    dev.nix                     # docker, libvirtd, ollama, shell/tool packages
  features/
    home-manager.nix            # all flake.homeModules.* + moa@fedora
    niri.nix                    # niri compositor + session
    oxwm.nix                    # optional X11 session + monitor layout script
  hosts/
    registry.nix                # host list + mkHost builder (start here)
    pc/{configuration,hardware}.nix
    lap/{configuration,hardware}.nix
    ser/{configuration,hardware}.nix
home/
  moa.nix                       # shared desktop dotfiles + programs
  hosts/pc.nix, hosts/laptop.nix# per-host home overrides
  server-common.nix             # headless home setup (TUI dotfiles only)
  server-{admin,vm,moa}.nix     # per-user extras on servers
  files/                        # migrated ~/.config tree
  niri-dms/, dms-seed/          # seeds for files DMS rewrites at runtime
```

`registry.nix` is the single place where hosts are assembled. Each host has a
small `configuration.nix` for machine-only tweaks and a `hardware.nix` for
disk UUIDs/kernel modules. Shared base, profiles and users are selected by the
builder, so adding a host does not duplicate the common setup.

## Adding a host

For another headless host (`ser2`):

1. `cp -r modules/hosts/ser modules/hosts/ser2`
2. In `ser2/hardware.nix`, rename `serHardware` → `ser2Hardware` and replace
   the disk UUIDs with `nixos-generate-config --show-hardware-config` output.
3. Add one entry to `flake.nixosConfigurations` in `modules/hosts/registry.nix`:

```nix
ser2 = mkHost {
  kind = "server";
  hostname = "ser2";
  hardware = self.nixosModules.ser2Hardware;
  config = self.nixosModules.serConfig;   # reuse the shared server profile
  homeUsers = {
    admin = self.homeModules.admin;
    vm = self.homeModules.vm;
    moa = self.homeModules.serMoa;
  };
};
```

Desktop clones (`pc2`, ...) use `kind = "desktop"` plus the desktop profiles
already handled by `mkHost`; only their `hardware.nix` and host-specific
`configuration.nix` need new files.

## Hardware configuration

`modules/hosts/<host>/hardware.nix` is a flake-parts module exposing
`flake.nixosModules.<host>Hardware`. Do not paste raw
`nixos-generate-config` output over it — keep the
`flake.nixosModules.<host>Hardware = { ... }: { ... };` wrapper. The `ser`
hardware file is copied from the PC; regenerate it on the real server.

## Server SSH access

`admin`, `vm` and `moa` currently accept the same public GitHub keys and
password auth/root login are disabled. Trim/rotate per user in
`modules/hosts/ser/configuration.nix` before exposing a server. After logging
in as `admin`, run `passwd admin` for sudo.

## Notes / gotchas

- **Niri + X11 coexist.** Niri is the Wayland desktop; GNOME and oxwm are
  selectable from GDM. `DISPLAY=:99` is only picked by fish under Wayland.
- **oxwm** enables a session in GDM plus a pre-WM RandR layout script. On `pc`,
  `configuration.nix` forces one X screen + RandR to avoid an Xorg 21.1
  Xinerama crash and alacritty's `UnsupportedExtension` panic.
- **DankMaterialShell (DMS)** from the `dank-material-shell` input is seeded
  once from `home/dms-seed/` and `home/niri-dms/` because it rewrites those
  files at runtime.
- **Spicetify** is applied at build time by `spicetify-nix`; do not run
  `spicetify apply` manually.

Standalone home-manager (non-NixOS):

```sh
nix run github:nix-community/home-manager -- switch --flake .#moa@fedora
```
