# Host: ser (headless server)
{ lib, ... }: {
  imports = [ ../common.nix ];

  networking.hostName = "ser";
  networking.useDHCP = lib.mkDefault true;
  networking.nameservers = [ "9.9.9.9" "1.1.1.1" ];

  services.openssh.settings.PasswordAuthentication = false;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
  };
}
