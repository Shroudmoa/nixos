# nixos

One flake, three hosts: `pc`, `laptop`, `server`. Shared settings live in
`modules/common.nix` and `modules/profiles/*`; machine-specific bits live in
`modules/hosts/<host>/`. This branch (`un`) is the host-based consolidation of
the old per-machine branches (`main`, `lap`, `ser`) and the desktop experiments
(`oxwm`, `niri`, `xfce4`). Niri stays the working desktop; oxwm is an optional
X11 session you can pick in GDM.

## Usage

```sh
# PC
sudo nixos-rebuild switch --flake .#pc
# Laptop
sudo nixos-rebuild switch --flake .#laptop
# Server (headless)
sudo nixos-rebuild switch --flake .#server
```

`#myMachine` is kept as a backwards-compatible alias for `#pc`.

On a slow machine: append `--max-jobs 1 --cores 2`.

Username is `moa` on the desktop hosts. Change it in `modules/common.nix` and
in `home/moa.nix` if you are not moa.

## Layout

```
flake.nix                      # inputs + flake-parts entry point (import-tree ./modules)
modules/
  parts.nix                    # supported systems
  common.nix                   # settings shared by pc + laptop
  profiles/
    desktop.nix                # niri + GNOME/X11, pipewire, printing, TeamViewer
    dev.nix                    # docker, libvirtd, ollama, shell/tool packages
  features/
    home-manager.nix           # flake.homeModules.{moa,pc,laptop} + moa@fedora
    niri.nix                   # niri compositor + session
    oxwm.nix                   # optional X11 session + monitor layout script
    server-home.nix            # headless home modules (serverCommon/Admin/Vm/Moa)
  hosts/
    pc/{default,configuration,hardware}.nix
    laptop/{default,configuration,hardware}.nix
    server/{default,configuration,hardware}.nix
home/
  moa.nix                      # shared desktop dotfiles + programs
  hosts/pc.nix                 # PC-only home overrides
  hosts/laptop.nix             # laptop-only packages
  server-common.nix            # headless home setup (reuses TUI dotfiles only)
  server-{admin,vm,moa}.nix    # per-user extras on the server
  server-files/fish/config.fish
  files/                       # migrated ~/.config tree (mirrors real paths)
  niri-dms/, dms-seed/         # seeds for files DMS rewrites at runtime
```

`home/moa.nix` walks `home/files/` recursively and maps every file to an
`xdg.configFile` entry, so `home/files/wezterm/wezterm.lua` lands at
`~/.config/wezterm/wezterm.lua`. The server uses a filtered subset instead.

## Hardware configuration (important)

`modules/hosts/<host>/hardware.nix` holds disk UUIDs, kernel modules and CPU
microcode. Each is a **flake-parts** module exposing
`flake.nixosModules.<host>Hardware`, which the host's `configuration.nix`
imports.

Do not paste `nixos-generate-config` output straight over it: that writes a
plain NixOS module and breaks the flake wrapper (infinite recursion on
`modulesPath`). Regenerate to a temp file and copy the body into the existing
`flake.nixosModules.<host>Hardware = { ... }: { ... };` wrapper:

```sh
nixos-generate-config --show-hardware-config > /tmp/hardware.nix
$EDITOR modules/hosts/<host>/hardware.nix
```

The server's hardware file is copied from the PC; regenerate it on the real
server before first boot.

## Server SSH access

`modules/hosts/server/configuration.nix` currently authorizes the public keys
from the `Shroudmoa` GitHub account for `admin`, `vm` and `moa` (all three get
the same keys). Password auth and root login are disabled. Trim/rotate those
keys per user before exposing the server. After logging in as `admin`, run
`passwd admin` for sudo.

## Notes / gotchas

- **Niri + X11 coexist.** Niri is the Wayland desktop; GNOME and oxwm are
  selectable from GDM. The global `DISPLAY=:99` was removed because it broke
  browsers in X11 sessions — `home/files/fish/config.fish` picks `:99` only
  under Wayland, otherwise GDM's real display (`:0`) is used.
- **oxwm** enables a session in GDM plus a pre-WM RandR layout script. On the
  PC, `configuration.nix` also forces one X screen + RandR to avoid an Xorg
  21.1 Xinerama crash and alacritty's `UnsupportedExtension` panic.
- **DankMaterialShell (DMS)** comes from the `dank-material-shell` flake input
  and runs as a systemd user service. DMS rewrites `~/.config/dms/*` and
  `~/.config/niri/dms/*.kdl`, so those are seeded once from `home/dms-seed/`
  and `home/niri-dms/` instead of being symlinked read-only.
- Files normally rewritten by apps (`mimeapps.list`, `gtk-3.0/bookmarks`,
  `qt5ct`/`qt6ct` configs) are linked read-only; delete an entry from
  `home/files/` if an app complains.
- **Spicetify** is applied at build time by `spicetify-nix`; do not run
  `spicetify apply` manually. Rebuild and restart Spotify.

Standalone home-manager (non-NixOS):

```sh
nix run github:nix-community/home-manager -- switch --flake .#moa@fedora
```
