# Niri is configured via home/files/niri/config.kdl (and the DMS seed);
# here we only enable the compositor and its session.
{ pkgs, ... }: {
  programs.niri = {
    enable = true;
    package = pkgs.niri;
  };
}
