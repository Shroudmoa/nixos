# Shared by every host (desktop + server).
# Host-only settings live in hosts/<name>/configuration.nix.
let
  # PUBLIC SSH keys (Shroudmoa GitHub account). Replace with your own keys
  # before installing on a machine you care about. No private keys here.
  sshKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPGMMayNOhJ3Kp4GtQ3k3T295QlyYxckkLbtv886rVJt github/Shroudmoa-1"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILv3om/HLoV63xomdJAaR7WHEK/lnSZkrOplJuhhWIVj github/Shroudmoa-2"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPDI/+HtQMCRPriuBGwiZMMcoYzB/Z0ZEnV5Nct18sl7 github/Shroudmoa-3"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC/ru+zhFetcMGIQ/ho4l0PVITGlcGrZFcK/KEH+nu2T github/Shroudmoa-4"
  ];
in
{ pkgs, lib, ... }: {
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nixpkgs.config.allowUnfree = true;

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

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  users.defaultUserShell = pkgs.fish;
  users.users.root.shell = pkgs.fish;
  programs.fish.enable = true;

  # Three users, same names on desktop and server.
  users.users.admin = {
    isNormalUser = true;
    description = "admin";
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = sshKeys;
  };
  users.users.vm = {
    isNormalUser = true;
    description = "vm";
    openssh.authorizedKeys.keys = sshKeys;
  };
  users.users.moa = {
    isNormalUser = true;
    description = "moa";
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "docker" ];
    openssh.authorizedKeys.keys = sshKeys;
  };
  security.sudo.wheelNeedsPassword = true;

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "no";
  };
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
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

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    users = lib.genAttrs [ "admin" "vm" "moa" ] (user:
      import ../home/default.nix user);
  };

  system.stateVersion = "25.11";
}
