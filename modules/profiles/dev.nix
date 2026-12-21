# Development / tooling packages for the desktop hosts.
{ pkgs, ... }: {
  virtualisation.libvirtd.enable = true;
  virtualisation.docker.enable = true;
  programs.virt-manager.enable = true;

  services.ollama.enable = true;
  programs.firefox.enable = true;

  programs.gpu-screen-recorder = {
    enable = true;
    ui.enable = true;
  };

  environment.systemPackages = with pkgs; [
    neovim
    wget
    git
    curl
    lazygit
    helix
    fish
    kitty
    telegram-desktop
    fuzzel
    btop
    alacritty
    (appimage-run.override {
      extraPkgs = pkgs: [
        pkgs.libgpg-error
      ];
    })
  ];
}
