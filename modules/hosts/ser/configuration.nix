# Host profile: headless server (ser, ser2, ser3, ...).
# Desktop bits are deliberately absent. Users come from modules/users/*.nix;
# this file only adds SSH keys, sudo/network/firewall and CLI packages.
let
  # Public SSH keys (from the Shroudmoa GitHub account) used to bootstrap the
  # headless hosts. PUBLIC keys only - no private keys or secrets in this repo.
  keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPGMMayNOhJ3Kp4GtQ3k3T295QlyYxckkLbtv886rVJt github/Shroudmoa-1"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILv3om/HLoV63xomdJAaR7WHEK/lnSZkrOplJuhhWIVj github/Shroudmoa-2"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPDI/+HtQMCRPriuBGwiZMMcoYzB/Z0ZEnV5Nct18sl7 github/Shroudmoa-3"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC/ru+zhFetcMGIQ/ho4l0PVITGlcGrZFcK/KEH+nu2T github/Shroudmoa-4"
  ];
in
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

    # SSH keys (public) from modules/users/keys.nix. Override per host if a
    # machine should only accept a subset.
    users.users.admin.openssh.authorizedKeys.keys = keys;
    users.users.vm.openssh.authorizedKeys.keys = keys;
    users.users.moa.openssh.authorizedKeys.keys = keys;

    security.sudo.wheelNeedsPassword = true;

    programs.mtr.enable = true;
    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        PubkeyAuthentication = true;
        PermitRootLogin = "no";
        X11Forwarding = false;
        AllowUsers = [ "admin" "vm" "moa" ];
      };
    };

    networking.firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
    };

    environment.systemPackages = with pkgs; [
      git
      curl
      wget
      fish
      tmux
      htop
      neovim
    ];

    system.stateVersion = "25.11";
  };
}
