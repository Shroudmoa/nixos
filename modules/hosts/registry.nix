# Host registry + builder.
#
# Adding a host is one entry here. To add `ser2`: copy modules/hosts/ser/ to
# modules/hosts/ser2/, rename its export from serHardware -> ser2Hardware,
# regenerate hardware.nix on the real machine, then add one line below.
{ self, inputs, ... }:
let
  mkHost = {
    kind,                       # "desktop" | "server"
    hostname,
    hardware,
    config,
    homeUsers,
    nameservers ? [ "9.9.9.9" "1.1.1.1" ],
  }:
  let
    desktop = kind == "desktop";
    users = if desktop then [ "moa" ] else [ "admin" "vm" "moa" ];
  in
  inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      {
        networking.hostName = hostname;
        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        networking.nameservers = nameservers;
      }
      inputs.home-manager.nixosModules.home-manager
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "hm-backup";
          users = homeUsers;
        };
      }
      hardware
      config
    ]
    ++ (if desktop then [
      self.nixosModules.common
      self.nixosModules.desktop
      self.nixosModules.dev
      self.nixosModules.oxwm
    ] else [ ])
    ++ (map (u: self.nixosModules.${"user-" + u}) users);
  };
in
{
  flake.nixosConfigurations = {
    # Desktop hosts
    pc = mkHost {
      kind = "desktop";
      hostname = "nixosbtw";
      hardware = self.nixosModules.pcHardware;
      config = self.nixosModules.pcConfig;
      homeUsers.moa = self.homeModules.pc;
    };
    lap = mkHost {
      kind = "desktop";
      hostname = "nixoslaptop";
      hardware = self.nixosModules.lapHardware;
      config = self.nixosModules.lapConfig;
      homeUsers.moa = self.homeModules.lap;
    };

    # Headless hosts (add ser2/ser3/ser4 here)
    ser = mkHost {
      kind = "server";
      hostname = "ser";
      hardware = self.nixosModules.serHardware;
      config = self.nixosModules.serConfig;
      homeUsers = {
        admin = self.homeModules.admin;
        vm = self.homeModules.vm;
        moa = self.homeModules.serMoa;
      };
    };
  };

  # Backwards-compatible aliases for existing installs / muscle memory.
  flake.nixosConfigurations.laptop = self.nixosConfigurations.lap;
  flake.nixosConfigurations.server = self.nixosConfigurations.ser;
  flake.nixosConfigurations.myMachine = self.nixosConfigurations.pc;
}
