# User: moa
# Desktop power-user; also exists on headless servers (SSH access).
{ ... }: {
  flake.nixosModules.user-moa = { ... }: {
    users.users.moa = {
      isNormalUser = true;
      description = "moa";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      # Desktop hosts may add more groups (docker/libvirtd) in their own config.
      # Server hosts add openssh.authorizedKeys.keys in their own config.
    };
  };
}
