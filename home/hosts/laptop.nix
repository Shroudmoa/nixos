# Laptop-only tools and helpers. The rest of the dotfiles are shared with the
# PC through ../moa.nix.
{ pkgs, ... }: {
  home.packages = with pkgs; [
    qutebrowser
    strongswan
    dig
    ffmpeg
    tea
    claude-code
    dmidecode
    just
    vhs
    blueman
    bluez
    i3lock
    maim
    xclip
  ];
}
