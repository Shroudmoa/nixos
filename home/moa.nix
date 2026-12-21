# Everything under ./files mirrors the real ~/.config 
# The `niri-dms` and `dms-seed` directories are handled separately (see the
# activation script) because DMS rewrites those files at runtime.

{ config, pkgs, lib, ... }:
let
  # Recursively collect every regular file under `dir` and return an attrset of
  # "relative/path" -> absolute source path, ready for `xdg.configFile`.
  collectFiles =
    dir:
    let
      go =
        base: prefix:
        lib.concatMapAttrs
          (
            name: type:
            let
              path = base + "/${name}";
              rel = if prefix == "" then name else "${prefix}/${name}";
            in
            if type == "directory" then go path rel else { ${rel} = path; }
          )
          (builtins.readDir base);
    in
    go dir "";
in
{
  home.username = "moa";
  home.homeDirectory = "/home/moa";
  home.stateVersion = "25.11";

  xdg.enable = true;

  # Niri is Wayland-only, so X11 apps (TeamViewer, OnlyOffice, Wireshark, ...)
  # need the separate Xwayland instance provided by xwayland-satellite. Keep a
  # fixed display number for it.
  #
  # home.sessionVariables only writes a shell profile (which nothing sources
  # here), so also expose DISPLAY to the graphical session via environment.d.
  # Fish gets it directly from home/files/fish/config.fish.
  home.sessionVariables.DISPLAY = ":99";
  systemd.user.sessionVariables.DISPLAY = ":99";

  systemd.user.services.xwayland-satellite = {
    Unit = {
      Description = "Xwayland outside your Wayland compositor";
      Documentation = [ "man:xwayland-satellite(1)" ];
      BindsTo = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      Requisite = [ "graphical-session.target" ];
    };
    Service = {
      Type = "notify";
      ExecStart = "${pkgs.xwayland-satellite}/bin/xwayland-satellite :99";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # Link the migrated ~/.config tree.
  # `programs.onlyoffice` generates this file from `settings` below, so skip
  xdg.configFile = lib.mapAttrs (_: source: { inherit source; }) (
    lib.filterAttrs
      (name: _:
        name != "onlyoffice/DesktopEditors.conf"
        && ! (lib.hasPrefix "spicetify/" name))
      (collectFiles ./files)
  );

  # DMS generates ~/.config/niri/dms/*.kdl and rewrites ~/.config/dms/*.json at
  # runtime, so we must NOT symlink them from the store (that would be
  # read-only). Instead seed them on first activation: existing files are left
  # untouched, so the real (already-configured) files win on this machine and
  # fresh machines get a working starting point that DMS can then rewrite.
  home.activation.seedRuntimeConfigs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    _seed_dir() {
      _target="$HOME/.config/$1"
      _src="$2"
      $DRY_RUN_CMD mkdir -p "$_target"
      for _f in "$_src"/*; do
        [ -e "$_f" ] || continue
        _base="$(basename "$_f")"
        if [ ! -e "$_target/$_base" ]; then
          $DRY_RUN_CMD cp -r "$_f" "$_target/$_base"
        fi
      done
    }
    _seed_dir "niri/dms" ${./niri-dms}
    _seed_dir "dms" ${./dms-seed}
  '';

  # Legacy compatibility symlink that some apps / older DMS docs expect.
  home.file.".config/DankMaterialShell".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dms";

  # DMS is not in nixpkgs; its flake ships the package and this home module.
  # Settings/clipboard/plugin files are intentionally left unmanaged (seeded
  # above) so the DMS settings GUI can keep writing them.
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
  };
  programs.zoxide = {
  enable = true;
  enableFishIntegration = true;
  };
  programs.onlyoffice = {
    enable = true;
    # Keep the migrated config values in the HM module so the generated file
    # remains the single source of truth. `lib.generators.toKeyValue` emits
    # Qt-style values verbatim.
    settings = {
      UITheme = "theme-contrast-dark";
      appdata = "@ByteArray(eyJ1c2VybmFtZSI6Im1vYSIsImxhbmdpZCI6ImVuLVVTIiwidWl0aGVtZSI6InRoZW1lLWNvbnRyYXN0LWRhcmsiLCJlZGl0b3JXaW5kb3dNb2RlIjpmYWxzZSwic3BlbGxjaGVja2RldGVjdCI6ImF1dG8iLCJ1c2VncHUiOnRydWUsInVzZWFpIjp0cnVlLCJyZXN0YXJ0Ijp0cnVlLCJjb3VudHJ5IjoiZW4iLCJ1c2NhbGluZyI6IjAifQ==)";
      editorWindowMode = false;
      forcedRtl = false;
      maximized = true;
      position = "@Rect(0 0 1912 1030)";
      savePath = "/home/moa/Desktop/project/main";
      titlebar = "custom";
    };
  };

  # Spicetify must be applied during the build: the Nix store is read-only, so
  # `spicetify apply` cannot patch Spotify at runtime. spicetify-nix bakes the
  # config, SpoTUI theme, and marketplace custom app into a patched Spotify
  # derivation and installs that in place of pkgs.spotify/spicetify-cli.
  programs.spicetify = {
    enable = true;
    theme = {
      name = "SpoTUI";
      src = ./files/spicetify/Themes/SpoTUI;
    };
    colorScheme = "SpoTUI - SkenS";
    enabledCustomApps = [
      {
        name = "marketplace";
        src = ./files/spicetify/CustomApps/marketplace;
      }
    ];
    experimentalFeatures = true;
    alwaysEnableDevTools = false;
  };
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };


  home.packages = with pkgs; [
    # shell & terminal
    fish
    starship
    zellij
    tmux
    yazi
    wezterm
    kitty
    alacritty
    # foot
    # ghostty
    # editors
    neovim
    helix
    vim
    lite-xl
    # cli
    btop
    htop
    fastfetch
    cava
    lazygit
    glow
    fzf
    ripgrep
    fd
    bat
    eza
    zoxide
    jq
    # launchers / bars / notifications
    # rofi
    # fuzzel
    wlogout
    # swaylock
    # swaynotificationcenter
    mako
    eww
    ironbar
    # waybar
    # quickshell
    # media
    mpv
    mpd
    ncmpcpp
    playerctl
    # theming / settings
    qt6Packages.qt6ct
    libsForQt5.qt5ct
    libsForQt5.qtstyleplugin-kvantum
    nwg-look
    nwg-displays
    xsettingsd
    wallust
    matugen
    # desktop utils
    xarchiver
    qalculate-gtk
    pavucontrol
    wireshark
    conky
    catnip
    fum
    aichat
    # wayland helpers
    grim
    slurp
    swappy
    wl-clipboard
    cliphist
    brightnessctl
    # portals
    xdg-desktop-portal
    xdg-desktop-portal-gtk
    xdg-desktop-portal-gnome
    xdg-desktop-portal-wlr
    # arcade
    rustup
    tdf
    remmina
    sshm
    tailscale
    openvpn
    librewolf
    age
    goose-cli
     cline
     pi-coding-agent
    codex
     freerdp
     gh 
     gcc
     gnumake
     # dotnet-sdk
     dotnet-sdk_10
     termshark
     glow
     openssl
     teamviewer
     xwayland-satellite
     onlyoffice-desktopeditors
     python314
     nmap
     brave
     teams-for-linux
     yt-dlp
     ente-auth
     bitwarden-desktop
     #
     # cliamp
     postgresql
    sqlite
    dbeaver-bin
     redis
     lazysql
     tor-browser
     tor
     wireguard-tools
     obs-studio
     # auto-editor
     kdePackages.kdenlive
     gh-dash
     presenterm
     cargo-dist
     cargo-auditable
     go
     docker-compose
     lazydocker
     opencode
     qutebrowser
     strongswan
     dig
     ffmpeg
     tea
     visidata
     claude-code
     nodejs
     pandoc
     typst
     mermaid-cli
     d2
     unzip
     dmidecode
     just
     vhs
     # proton-cli
  ];


  programs.home-manager.enable = true;
}
