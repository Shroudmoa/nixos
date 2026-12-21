{ self, inputs, ... }:
let
  # Shared desktop home: dotfiles + DMS + Spicetify + Zen. Host modules layer
  # their own overrides on top of it.
  desktopHome = {
    imports = [
      (import ../../home/moa.nix)
      inputs.spicetify-nix.homeManagerModules.spicetify
      inputs.dank-material-shell.homeModules.dank-material-shell
      inputs.zen-browser.homeModules.beta
    ];
  };
in
{
  # Home-manager module lives outside ./modules so import-tree does not try to
  # evaluate it as a flake-parts module.
  flake.homeModules.moa = desktopHome;                       # desktop base
  flake.homeModules.pc = {
    imports = [ desktopHome (import ../../home/hosts/pc.nix) ];
  };
  flake.homeModules.laptop = {
    imports = [ desktopHome (import ../../home/hosts/laptop.nix) ];
  };
  flake.homeModules.lap = {
    imports = [ desktopHome (import ../../home/hosts/laptop.nix) ];
  };

  # Headless server home modules (shared shell setup + per-user extras).
  flake.homeModules.serverCommon = {
    imports = [ (import ../../home/server-common.nix) ];
  };
  flake.homeModules.admin = {
    imports = [ (import ../../home/server-admin.nix) ];
  };
  flake.homeModules.vm = {
    imports = [ (import ../../home/server-vm.nix) ];
  };
  flake.homeModules.serMoa = {
    imports = [ (import ../../home/server-moa.nix) ];
  };

  # Aliases used by older host configs.
  flake.homeModules.serverAdmin = self.homeModules.admin;
  flake.homeModules.serverVm = self.homeModules.vm;
  flake.homeModules.serverMoa = self.homeModules.serMoa;

  # Standalone home-manager for non-NixOS machines:
  #   nix run github:nix-community/home-manager -- switch --flake .#moa@fedora
  flake.homeConfigurations."moa@fedora" = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    modules = [ desktopHome ];
  };
}
