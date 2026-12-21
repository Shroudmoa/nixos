# Development / tooling profile for desktop hosts.
{ ... }: {
  flake.nixosModules.dev = { pkgs, ... }: {
    virtualisation.libvirtd.enable = true;
    virtualisation.docker.enable = true;
    programs.virt-manager.enable = true;

    services.ollama.enable = true;
    programs.firefox.enable = true;

    programs.gpu-screen-recorder = {
      enable = true;
      ui.enable = true;
    };

    # Desktop dev user needs access to docker/libvirt.
    users.users.moa.extraGroups = [ "libvirtd" "docker" ];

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
  };
}
