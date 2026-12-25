# Host: lap (laptop)
{ lib, ... }: {
  imports = [ ../common.nix ../desktop.nix ];

  networking.hostName = "nixoslaptop";
  networking.networkmanager.enable = true;
  networking.nameservers = [ "9.9.9.9" "1.1.1.1" ];

  # Skip the heavier desktop services on the laptop.
  services.ollama.enable = lib.mkForce false;
  programs.firefox.enable = lib.mkForce false;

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
}
