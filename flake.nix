{
  description = "NixOS configurations";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Desktop-only home-manager modules.
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    spicetify-nix.inputs.nixpkgs.follows = "nixpkgs";

    dank-material-shell.url = "github:AvengeMedia/DankMaterialShell";
    dank-material-shell.inputs.nixpkgs.follows = "nixpkgs";

    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";

    # Our oxwm fork: upstream v0.12.0 plus multi-monitor focus fixes on master.
    # Used as a plain source to override pkgs.oxwm.src in hosts/desktop.nix.
    oxwm-fork = {
      url = "github:Shroudmoa/oxwm";
      flake = false;
    };
  };

  outputs = inputs:
    let
      inherit (inputs.nixpkgs) lib;

      # Each host is just hosts/<name>/configuration.nix +
      # hosts/<name>/hardware-configuration.nix (standard nixos-generate-config output).
      mkHost = name: lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          inputs.home-manager.nixosModules.home-manager
          { home-manager.extraSpecialArgs = { inherit inputs; }; }
          ./hosts/${name}/configuration.nix
          ./hosts/${name}/hardware-configuration.nix
        ];
      };
    in {
      nixosConfigurations = rec {
        pc = mkHost "pc";
        lap = mkHost "lap";
        ser = mkHost "ser";

        # Aliases for older installs.
        myMachine = pc;
        laptop = lap;
        server = ser;
      };
    };
}
