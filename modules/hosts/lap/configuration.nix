# Host-specific config for `lap` (laptop). Shared base/profiles/users are
# wired by modules/hosts/default.nix.
{ lib, ... }: {
  flake.nixosModules.lapConfig = {
    networking.networkmanager.enable = true;

    # This host deliberately skips the heavier desktop services.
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
  };
}
