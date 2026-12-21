# GUI desktop profile shared by pc + lap: niri (Wayland) as the working
# default, GNOME/X11 available from GDM, and an optional oxwm session.
{ self, ... }: {
  flake.nixosModules.desktop = { pkgs, ... }: {
    imports = [ self.nixosModules.niri ];

    services.xserver.enable = true;
    services.xserver.xkb = {
      layout = "de";
      variant = "";
    };
    services.teamviewer.enable = true;

    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;

    services.printing.enable = true;

    security.rtkit.enable = true;
    services.pulseaudio.enable = false;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # Work around patchelf 0.19.2 producing overlapping LOAD segments in
    # autoPatchelf'd non-PIE binaries, which makes teamviewerd crash in ld.so
    # before it even starts (NixOS/nixpkgs#576412). A 2 MiB page keeps .dynamic
    # in its own writable segment. Remove once patchelf >= 0.19.3 lands.
    nixpkgs.overlays = [
      (final: prev: {
        teamviewer = prev.teamviewer.overrideAttrs (old: {
          patchelfFlags = (old.patchelfFlags or [ ]) ++ [ "--page-size" "2097152" ];
          # The GUI is X11-only; fall back to the xwayland-satellite display
          # (see home/moa.nix) when launched from a shell without DISPLAY set.
          makeWrapperArgs = (old.makeWrapperArgs or [ ]) ++ [
            "--set-default"
            "DISPLAY"
            ":99"
          ];
          # TeamViewer's embedded QtWebEngine (used for the company SSO window)
          # dlopens the hard-coded name "libudev.so.0". Modern systemd only ships
          # libudev.so.1, so that dlopen fails and Chromium's udev loader triggers
          # an IMMEDIATE_CRASH() (SIGTRAP) as soon as the embedded browser starts.
          # RTlib is already in libQt5WebEngineCore.so.5's RUNPATH, so a compat
          # symlink there is found by dlopen without changing LD_LIBRARY_PATH.
          postFixup = (old.postFixup or "") + ''
            ln -sf ${final.systemd}/lib/libudev.so.1 \
              "$out/share/teamviewer/tv_bin/RTlib/libudev.so.0"
          '';
        });
      })
    ];
  };
}
