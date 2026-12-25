# Host profile: headless server (ser, ser2, ser3, ...).
# Desktop bits are deliberately absent. Users come from modules/users/*.nix;
# this file only adds credentials, sudo/network/firewall and CLI packages.
{
  flake.nixosModules.serConfig = { lib, pkgs, ... }: {
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    networking.useDHCP = lib.mkDefault true;
    networking.nameservers = [ "9.9.9.9" "1.1.1.1" ];

    time.timeZone = "Europe/Berlin";
    i18n.defaultLocale = "en_US.UTF-8";
    console.keyMap = "de";

    users.defaultUserShell = pkgs.fish;
    programs.fish.enable = true;

    # VM credentials: root and the single user `moa` both use password "vm".
    # SHA-512 hash of "vm"; replace before exposing this host.
    users.users.root.hashedPassword = "$6$zP/SH0/aWbLs98N2$LUsDtpgG/9tXp.l2CRJH4aaAFh3bVa7fkatRYCViOl18PexkHxG5YsHseKXhhklYAvqOyxOrqhbpHS1NBy9Uj0";
    users.users.moa.hashedPassword = "$6$zP/SH0/aWbLs98N2$LUsDtpgG/9tXp.l2CRJH4aaAFh3bVa7fkatRYCViOl18PexkHxG5YsHseKXhhklYAvqOyxOrqhbpHS1NBy9Uj0";

    security.sudo.wheelNeedsPassword = true;

    programs.mtr.enable = true;
    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = true;
        PubkeyAuthentication = true;
        PermitRootLogin = "yes";
        X11Forwarding = false;
        AllowUsers = [ "root" "moa" ];
      };
    };

    networking.firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
    };

    environment.systemPackages = with pkgs; [
      git
      btop
      curl
      wget
      fish
      tmux
      neovim
      lazygit
      yazi

    ];

    system.stateVersion = "25.11";
  };
}
