# User: admin
# Administrative account (sudo via wheel). Intended for server management.
{ ... }: {
  flake.nixosModules.user-admin = { ... }: {
    users.users.admin = {
      isNormalUser = true;
      description = "admin";
      extraGroups = [ "wheel" ];
      # SSH keys are set per-host (see the host config).
    };
  };
}
