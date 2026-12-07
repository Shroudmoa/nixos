# bloated and slow nixos config (dont use!! + viruses as desert baked in btw)

check the pkgs first and delete the ones that u dont want + eather change the username (moa) to ur username in the dotfiles or just make a moa user + password to check the setup out and then change  "moa" to ur username. 

## Usage

```sh
cd ~
git clone https://github.com/Shroudmoa/nixos myNixOS
sudo nixos-rebuild switch --flake ~/myNixOS#myMachine
```

or when u have a toaster like me :

```sh
sudo nixos-rebuild switch --flake ~/myNixOS#myMachine --max-jobs 1 --cores 2
`


Also checkout

![nixava](https://img.shields.io/badge/GitHub-nixava-181717?style=for-the-badge&logo=github)

https://github.com/Shroudmoa/nixava

### Hardware configuration (important)

`modules/hosts/my-machine/hardware.nix` holds the machine-specific bits (disk
UUIDs, kernel modules, CPU microcode). It is a **flake-parts** module exposing
`flake.nixosModules.myMachineHardware`, which `configuration.nix` imports.

Do not paste `nixos-generate-config` output straight over it: that writes a
plain NixOS module and breaks the flake wrapper (infinite recursion on
`modulesPath`). Regenerate to a temp file and copy the body into the existing
`flake.nixosModules.myMachineHardware = { ... }: { ... };` wrapper:

```sh
nixos-generate-config --show-hardware-config > /tmp/hardware.nix
$EDITOR modules/hosts/my-machine/hardware.nix
```

The `fileSystems.*.device` UUIDs are specific to this machine — check them with
`lsblk -f` after a reinstall or disk change. Keep this file tracked in git, a
fresh clone needs it to build.



------------------------------------------------------------------------
## Layout

```
flake.nix                     # inputs + flake-parts entry point
modules/                      # everything here is auto-imported by import-tree
  parts.nix                   # flake-parts: supported systems
  features/
    home-manager.nix          # exposes flake.homeModules.moa + flake.homeConfigurations
    niri.nix                  # enables the niri compositor + session (package = pkgs.niri)
  hosts/
    my-machine/
      default.nix             # nixosConfigurations.myMachine
      configuration.nix       # system config + wires home-manager.users.moa
      hardware.nix            # generated hardware config
home/                         # NOT auto-imported (kept outside modules/)
  moa.nix                     # the home-manager module (links ./files via xdg.configFile)
  files/                      # migrated ~/.config tree (mirrors the real paths)
    niri/config.kdl
    wezterm/wezterm.lua
    fish/config.fish
    ... (everything under ~/.config that is real config)
  niri-dms/                   # seed for ~/.config/niri/dms/*.kdl (DMS rewrites these)
  dms-seed/                   # seed for ~/.config/dms/* (DMS rewrites these at runtime)
```

### How the configs are wired

`home/moa.nix` walks `home/files/` recursively and maps every file to an
`xdg.configFile` entry, so `home/files/wezterm/wezterm.lua` lands at
`~/.config/wezterm/wezterm.lua`. To add/change a config, just drop the file in
`home/files/` at the matching path.

The `niri/dms/*.kdl` files and the `dms/*` files are **not** symlinked from the
store, because DankMaterialShell regenerates them at runtime. Instead an
activation script seeds them once (only if missing) into `~/.config/niri/dms/`
and `~/.config/dms/`. The includes in `niri/config.kdl` use
`include optional=true "dms/..."` so niri still starts if DMS has not run yet.

## Notes / gotchas ("SHUT UP NERD" -Newton)

- **DuckMaterialShell (`dms`)** is installed from the `dank-material-shell` flake
  input (built from source), and started via its systemd user service
  (`dms.service`, bound to `graphical-session.target`). The migrated `dms/*`
  files are seeded once into `~/.config/dms/` so the settings GUI keeps working.
- Some migrated files are normally rewritten by their app at runtime (e.g.
  `mimeapps.list`, `gtk-3.0/bookmarks`, `qt5ct`/`qt6ct` configs). They are linked
  read-only; if an app complains, delete that entry from `home/files/`.

### DuckMaterialShell (DMS)

DMS is not in nixpkgs, so the `dank-material-shell` flake input provides the
`dms-shell` package and a home-manager module (imported in
`modules/features/home-manager.nix`). `home/moa.nix` enables it:

```nix
programs.dank-material-shell = {
  enable = true;
  systemd.enable = true;   # dms.service, bound to graphical-session.target
};
```

The DMS *settings* (`~/.config/dms/settings.json`, `clsettings.json`,
`plugin_settings.json`) are deliberately **not** managed declaratively, so the
DMS settings GUI can keep writing them; they are seeded once from `home/dms-seed/`
(see above). DMS is started by its systemd user service, so `niri/config.kdl`
does not spawn it.

### Spicetify

`programs.spicetify` in `home/moa.nix` uses the `spicetify-nix` input to apply
Spicetify **at build time**, because the Nix store is read-only and Spicetify
cannot patch Spotify's assets at runtime. The SpoTUI theme and marketplace
custom app under `home/files/spicetify/` are baked into a patched Spotify
derivation that replaces `pkgs.spotify` in the user profile.

Do not run `spicetify apply` manually. Rebuild with `ni` and restart Spotify;
the patched package contains the generated `config-xpui.ini`, theme, and app.





