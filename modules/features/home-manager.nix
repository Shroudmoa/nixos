{ inputs, ... }:
let
  # Shared desktop home module: our dotfiles plus the DMS, Spicetify and Zen
  # home modules. Host modules below layer their own overrides on top of it.
  baseHomeModule = {
    imports = [
      (import ../../home/moa.nix)
      inputs.spicetify-nix.homeManagerModules.spicetify
      inputs.dank-material-shell.homeModules.dank-material-shell
      inputs.zen-browser.homeModules.beta
    ];
  };
in
{
  # The home-manager module lives outside ./modules so that import-tree does
  # not try to evaluate it as a flake-parts module.
  flake.homeModules.moa = baseHomeModule; # backwards-compatible alias
  flake.homeModules.pc = {
    imports = [
      baseHomeModule
      (import ../../home/hosts/pc.nix)
    ];
  };
  flake.homeModules.laptop = {
    imports = [
      baseHomeModule
      (import ../../home/hosts/laptop.nix)
    ];
  };

  # Standalone home-manager config for non-NixOS machines:
  #   nix run github:nix-community/home-manager -- switch --flake .#moa@fedora
  flake.homeConfigurations."moa@fedora" = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    modules = [ baseHomeModule ];
  };
}
