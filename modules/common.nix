# Shared base for desktop hosts (pc, lap).
# Users are defined in modules/users/*.nix and selected per-host.
# The server host is self-contained; see modules/hosts/ser/configuration.nix.
{ ... }: {
  flake.nixosModules.common = { pkgs, ... }: {
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    time.timeZone = "Europe/Berlin";
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "de_DE.UTF-8";
      LC_IDENTIFICATION = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_NAME = "de_DE.UTF-8";
      LC_NUMERIC = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TELEPHONE = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
    };
    console.keyMap = "de";

    nixpkgs.config.allowUnfree = true;

    users.defaultUserShell = pkgs.fish;
    users.users.root.shell = pkgs.fish;

    programs.fish.enable = true;
    programs.mtr.enable = true;
    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    services.openssh.enable = true;
    services.tailscale = {
      enable = true;
      extraSetFlags = [ "--accept-dns=false" ];
    };

    system.stateVersion = "25.11";
  };
}
