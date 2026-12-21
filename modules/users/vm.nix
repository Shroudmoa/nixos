# User: vm
# Low-privilege account for VM/service use.
{ ... }: {
  flake.nixosModules.user-vm = { ... }: {
    users.users.vm = {
      isNormalUser = true;
      description = "vm";
      # SSH keys are set per-host (see the host config).
    };
  };
}
