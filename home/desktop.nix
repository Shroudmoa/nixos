# Desktop-only home-manager add-on for moa (imported by hosts/desktop.nix).
{ config, pkgs, lib, inputs, ... }: {
  # Do NOT export DISPLAY globally: GDM/Xorg gives X11 sessions their real
  # display (:0). Fish picks :99 only for Wayland/niri sessions.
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

  # Populate cliphist on Wayland for rofi's clipboard mode. X11/oxwm sessions
  # have no Wayland clipboard to watch, so exit cleanly instead of looping.
  # They are covered by the cliphist-x11 service below.
  systemd.user.services.cliphist = {
    Unit = {
      Description = "Clipboard history for Wayland (cliphist)";
      BindsTo = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      Requisite = [ "graphical-session.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.writeShellScript "cliphist-watch" ''
        if [ -z "''${WAYLAND_DISPLAY:-}" ]; then
          exit 0
        fi
        ${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store &
        text=$!
        ${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store &
        image=$!
        wait "$text" "$image"
      ''}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # Populate cliphist from the X11 CLIPBOARD selection in oxwm sessions so
  # Mod+V actually sees copied text/images. Skip Wayland sessions (including
  # Xwayland, where DISPLAY and WAYLAND_DISPLAY are both set) to avoid two
  # watchers writing the same history.
  systemd.user.services.cliphist-x11 = {
    Unit = {
      Description = "Clipboard history for X11 (cliphist)";
      BindsTo = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      Requisite = [ "graphical-session.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.writeShellScript "cliphist-x11-watch" ''
        export PATH="${pkgs.xclip}/bin:${pkgs.cliphist}/bin:${pkgs.coreutils}/bin:$PATH"
        if [ -z "''${DISPLAY:-}" ] || [ -n "''${WAYLAND_DISPLAY:-}" ]; then
          exit 0
        fi
        tmp=$(mktemp)
        trap 'rm -f "$tmp"' EXIT
        last=""
        while true; do
          targets=$(timeout 2 xclip -selection clipboard -o -t TARGETS 2>/dev/null || true)
          choice=""
          for target in UTF8_STRING "text/plain;charset=utf-8" STRING text/plain TEXT image/png; do
            if printf '%s\n' "$targets" | grep -qxF "$target"; then
              choice="$target"
              break
            fi
          done
          if [ -n "$choice" ] && timeout 10 xclip -selection clipboard -o -t "$choice" > "$tmp" 2>/dev/null && [ -s "$tmp" ]; then
            hash=$(sha256sum "$tmp" | cut -d' ' -f1)
            if [ "$hash" != "$last" ] && cliphist store < "$tmp"; then
              last="$hash"
            fi
          fi
          sleep 0.4
        done
      ''}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # DMS rewrites these files at runtime, so seed them on first activation
  # instead of symlinking read-only configs from the store.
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

  home.file.".config/DankMaterialShell".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dms";

  imports = [
    inputs.spicetify-nix.homeManagerModules.spicetify
    inputs.dank-material-shell.homeModules.dank-material-shell
    inputs.zen-browser.homeModules.beta
  ];

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
  };
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };
  # Remmina forces gtk-application-prefer-dark-theme from its own pref, which
  # overrides settings.ini. The file is app-managed, so patch it in place.
  home.activation.remminaDarkTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    pref="$HOME/.config/remmina/remmina.pref"
    if [ -f "$pref" ]; then
      run ${pkgs.gnused}/bin/sed -i 's/^dark_theme=.*/dark_theme=true/' "$pref"
    fi
  '';

  programs.onlyoffice = {
    enable = true;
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

  home.packages = with pkgs; [
    # rofi-calc only adds a mode (see scripts/rofi-calc.sh); drun startup is unchanged.
    (rofi.override { plugins = [ rofi-calc ]; })
    fuzzel
    wlogout
    mako
    eww
    ironbar
    mpv
    mpd
    ncmpcpp
    playerctl
    qt6Packages.qt6ct
    libsForQt5.qt5ct
    libsForQt5.qtstyleplugin-kvantum
    nwg-look
    nwg-displays
    xsettingsd
    flat-remix-gtk
    flat-remix-icon-theme
    wallust
    matugen
    xarchiver
    qalculate-gtk
    pavucontrol
    wireshark
    conky
    catnip
    fum
    feh
    aichat
    grim
    slurp
    swappy
    wl-clipboard
    cliphist
    brightnessctl
    xdg-desktop-portal
    xdg-desktop-portal-gtk
    xdg-desktop-portal-gnome
    xdg-desktop-portal-wlr
    rustup
    tdf
    remmina
    sshm
    tailscale
    openvpn
    librewolf
    goose-cli
    cline
    pi-coding-agent
    codex
    freerdp
    gh
    gcc
    gnumake
    dotnet-sdk_10
    termshark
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
    postgresql
    sqlite
    dbeaver-bin
    redis
    lazysql
    tor-browser
    tor
    wireguard-tools
    obs-studio
    kdePackages.kdenlive
    gh-dash
    presenterm
    cargo-dist
    cargo-auditable
    go
    docker-compose
    lazydocker
    opencode
    visidata
    nodejs
    pandoc
    typst
    mermaid-cli
    d2
    element-desktop
    kooha
    xclip
    maim
    flameshot
    ffmpeg
    swaylock
    i3lock
    claude-code
  ];
}
