# The PC host. Everything shared with the laptop lives in modules/common.nix
# and modules/profiles/*; only machine-specific bits stay here.
{ self, inputs, pkgs, ... }: {
  flake.nixosModules.pcConfiguration = {
    imports = [
      self.nixosModules.pcHardware
      self.nixosModules.common
      self.nixosModules.desktop
      self.nixosModules.dev
      self.nixosModules.oxwm
      inputs.home-manager.nixosModules.home-manager
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    networking.hostName = "nixosbtw";
    networking.networkmanager.enable = true;
    networking.networkmanager.plugins = with pkgs; [
      networkmanager-openvpn
    ];
    services.openvpn.servers.visionmaxx = {
      autoStart = false;
      config = ''
        config /etc/openvpn/client/visionmaxx.conf
      '';
    };
    networking.nameservers = [
      "192.168.0.1"
      "192.168.1.10"
      "192.168.1.11"
      "9.9.9.9"
    ];
    networking.firewall.enable = false;

    # Two GPUs: one X screen + RandR instead of Xinerama. Xinerama with two
    # active modesetting screens crashes Xorg 21.1 on VT switch and disables
    # RandR (alacritty then panics with "UnsupportedExtension"). The second GPU
    # is left unconfigured so Xorg adds it as a GPU screen and AutoBindGPU
    # exposes its output on :0.
    services.xserver.videoDrivers = [ ];
    services.xserver.extraConfig = ''
      Section "Device"
        Identifier "Device-gpu"
        Driver "modesetting"
        BusID "PCI:1:0:0"
      EndSection
      Section "Screen"
        Identifier "Screen-gpu"
        Device "Device-gpu"
        DefaultDepth 24
      EndSection
    '';
    services.xserver.serverLayoutSection = ''
      Screen 0 "Screen-gpu" 0 0
      Option "AutoBindGPU" "true"
    '';

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hm-backup";
      users.moa = self.homeModules.pc;
    };
  };
}
