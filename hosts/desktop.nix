# Shared by desktop hosts (pc, lap). Imported from their configuration.nix.
{ pkgs, inputs, ... }: {
  imports = [ ./niri.nix ];

  # X11 (GNOME + optional oxwm) alongside niri (Wayland).
  services.xserver.enable = true;
  services.xserver.xkb = { layout = "de"; variant = ""; };
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.xserver.windowManager.oxwm.enable = true;
  security.pam.services.i3lock.enable = true;

  # Runs before the WM starts: oxwm 0.12 crashes if RandR changes geometry
  # while it is running.
  services.xserver.displayManager.sessionCommands = ''
    XRANDR=${pkgs.xrandr}/bin/xrandr PYTHON3=${pkgs.python3}/bin/python3 ${pkgs.bash}/bin/bash ${./oxwm-monitors.sh} || true
    FEH=${pkgs.feh}/bin/feh ${pkgs.bash}/bin/bash ${./oxwm-wallpaper.sh} || true
  '';

  services.teamviewer.enable = true;
  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--accept-dns=false" ];
  };

  services.printing.enable = true;
  security.rtkit.enable = true;
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  virtualisation.libvirtd.enable = true;
  virtualisation.docker.enable = true;
  programs.virt-manager.enable = true;
  services.ollama.enable = true;
  programs.firefox.enable = true;
  programs.gpu-screen-recorder = {
    enable = true;
    ui.enable = true;
  };

  # Icons in rofi (GoMono Nerd Font) and the oxwm bar.
  fonts.packages = with pkgs; [ nerd-fonts.go-mono ];

  environment.systemPackages = with pkgs; [
    neovim
    lazygit
    helix
    kitty
    telegram-desktop
    fuzzel
    btop
    alacritty
    feh
    (appimage-run.override {
      extraPkgs = pkgs: [ pkgs.libgpg-error ];
    })
  ];

  # TeamViewer workaround: patchelf 0.19.2 produces overlapping LOAD segments
  # in non-PIE binaries (NixOS/nixpkgs#576412), and QtWebEngine dlopens
  # libudev.so.0. Remove once patchelf >= 0.19.3 lands.
  nixpkgs.overlays = [
    # Build oxwm from our fork (Shroudmoa/oxwm master), which carries the
    # multi-monitor focus fixes on top of upstream v0.12.0.
    (final: prev: {
      oxwm = prev.oxwm.overrideAttrs (_old: {
        src = inputs.oxwm-fork;
      });
    })
    (final: prev: {
      teamviewer = prev.teamviewer.overrideAttrs (old: {
        patchelfFlags = (old.patchelfFlags or [ ]) ++ [ "--page-size" "2097152" ];
        makeWrapperArgs = (old.makeWrapperArgs or [ ]) ++ [
          "--set-default" "DISPLAY" ":99"
        ];
        postFixup = (old.postFixup or "") + ''
          ln -sf ${final.systemd}/lib/libudev.so.1 \
            "$out/share/teamviewer/tv_bin/RTlib/libudev.so.0"
        '';
      });
    })
  ];

  # Desktop-only home modules for moa; admin and vm stay minimal.
  home-manager.users.moa.imports = [ ../home/desktop.nix ];
}
