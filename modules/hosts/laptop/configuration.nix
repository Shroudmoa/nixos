# The laptop host. Same desktop base as the PC, plus lid/power and Bluetooth
# tweaks and its own hardware config (different UUIDs, sdhci_pci).
{ self, inputs, ... }: {
  flake.nixosModules.laptopConfiguration = {
    imports = [
      self.nixosModules.laptopHardware
      self.nixosModules.common
      self.nixosModules.desktop
      self.nixosModules.dev
      self.nixosModules.oxwm
      inputs.home-manager.nixosModules.home-manager
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    networking.hostName = "nixoslaptop";
    networking.networkmanager.enable = true;
    networking.nameservers = [
      "9.9.9.9"
      "1.1.1.1"
    ];

    # The laptop branch deliberately skipped these heavy desktop services.
    services.ollama.enable = false;
    programs.firefox.enable = false;

    services.logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
      HandleLidSwitchDocked = "ignore";
    };

    services.pipewire.wireplumber.extraConfig.bluetoothEnhancements = {
      "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
      };
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hm-backup";
      users.moa = self.homeModules.laptop;
    };
  };
}
