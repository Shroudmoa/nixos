# Optional X11 window manager, selectable from GDM alongside niri/GNOME.
# Niri stays the everyday session; oxwm is just available when X11 is wanted.
#
# The monitor script runs before the WM starts: oxwm 0.12 crashes in
# updateGeom() if RandR changes the root geometry while it is running.
{ ... }: {
  flake.nixosModules.oxwm = { pkgs, ... }: {
    services.xserver.windowManager.oxwm.enable = true;
    security.pam.services.i3lock.enable = true;

    services.xserver.displayManager.sessionCommands = ''
      XRANDR=${pkgs.xrandr}/bin/xrandr ${pkgs.bash}/bin/bash ${./oxwm-monitors.sh} || true
    '';
  };
}
