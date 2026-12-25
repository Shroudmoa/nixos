# Host: pc
{ pkgs, ... }: {
  imports = [ ../common.nix ../desktop.nix ];

  networking.hostName = "nixosbtw";
  networking.networkmanager.enable = true;
  networking.networkmanager.plugins = with pkgs; [ networkmanager-openvpn ];
  services.openvpn.servers.visionmaxx = {
    autoStart = false;
    config = ''
      config /etc/openvpn/client/visionmaxx.conf
    '';
  };
  # Order matters: VPN-internal resolvers first, then public fallback.
  networking.nameservers = [
    "192.168.1.10"
    "192.168.1.11"
    "192.168.0.1"
    "9.9.9.9"
    "1.1.1.1"
  ];
  networking.firewall.enable = false;
  services.timesyncd.enable = false;

  # Two GPUs: one X screen + RandR instead of Xinerama. Xinerama with two
  # active modesetting screens crashes Xorg 21.1 on VT switch and disables
  # RandR (alacritty then panics with "UnsupportedExtension").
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
}
