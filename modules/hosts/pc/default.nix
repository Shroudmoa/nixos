{ self, inputs, ... }:
let
  pc = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.pcConfiguration
    ];
  };
in
{
  flake.nixosConfigurations.pc = pc;

  # Backwards-compatible alias: existing installs still use #myMachine.
  flake.nixosConfigurations.myMachine = pc;
}
