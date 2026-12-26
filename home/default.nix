# Shared home-manager config for admin, vm and moa on every host.
# Links the dotfiles in ./files into ~/.config.
user: { pkgs, lib, ... }:
let
  collectFiles =
    dir:
    let
      go = base: prefix:
        lib.concatMapAttrs
          (name: type:
            let
              path = base + "/${name}";
              rel = if prefix == "" then name else "${prefix}/${name}";
            in
            if type == "directory" then go path rel else { ${rel} = path; })
          (builtins.readDir base);
    in
    go dir "";

  # Spicetify themes are handled by programs.spicetify; OnlyOffice generates
  # its DesktopEditors.conf from programs.onlyoffice.settings.
  configFiles = lib.filterAttrs (name: _:
    name != "onlyoffice/DesktopEditors.conf"
    && ! (lib.hasPrefix "spicetify/" name))
    (collectFiles ./files);
in
{
  home.username = user;
  home.homeDirectory = "/home/${user}";
  home.stateVersion = "25.11";

  xdg.enable = true;
  xdg.configFile = lib.mapAttrs (_: source: { inherit source; }) configFiles;

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "less";
  };

  home.packages = with pkgs; [
    fish
    starship
    zoxide
    tmux
    zellij
    yazi
    fzf
    ripgrep
    fd
    bat
    eza
    lua
    powershell
    zig
    jq
    neovim
    helix
    vim
    lazygit
    glow
    htop
    btop
    fastfetch
    age
    unzip
    zip
  ];

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };
  programs.home-manager.enable = true;
}
