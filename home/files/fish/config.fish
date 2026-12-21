set fish_greeting
set -gx EDITOR nvim

# Niri is Wayland-only, so X11 apps there use xwayland-satellite on :99.
# Under X11 (GDM -> oxwm/GNOME) keep GDM's real DISPLAY (:0) instead — forcing
# :99 here made browsers and other GUI apps fail with "no display".
if test "$XDG_SESSION_TYPE" = wayland
    set -gx DISPLAY :99
else if test "$DISPLAY" = :99; and test -S /tmp/.X11-unix/X0
    set -gx DISPLAY :0
end
######################################################
alias c='cd ..'
alias yy='z'
alias x='zi'
alias q='cd "$(find . -mindepth 1 -maxdepth 6 -type d | fzf)"'
alias g='glow'
alias wire='sudo env DISPLAY=$DISPLAY QT_QPA_PLATFORM=xcb QT_QPA_PLATFORMTHEME=qt6ct QT_STYLE_OVERRIDE=kvantum wireshark'
alias h='cd ~/shroud'
alias n='cd ~/myNixOS'
alias a='cd ~/awesome'


alias ni='sudo nixos-rebuild switch --flake ~/myNixOS#myMachine'
alias re='systemctl --user restart dms 2>/dev/null || pkill -f dms'
alias gc='sudo nix-collect-garbage -d && nix-collect-garbage -d'

alias max="sshm" 
alias m="mirador" #https://github.com/jchultarsky/mirador.git
alias d="clear && ls"


alias b='cd -'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias fkill='ps aux | fzf | awk "{print \$2}" | xargs -r kill'

alias l='eza --tree --level=2 --icons'
alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --group-directories-first --git'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'
alias llt='eza -lah --tree --level=2 --icons'
############################################lazy stuff
alias ghl='gh repo list --limit 100'
alias ghnew='gh repo create'
alias ghdel='gh repo delete'


alias gs='git status -sb'
alias gd='git diff --stat'
alias gl='git log --oneline --graph -15'

alias lg='lazygit'
alias lc='lazydocker'   
alias lq='lazysql'

#############################################
alias nit='nitch'
alias icat='kitten icat'
export LS_COLORS="*.ini=31:*.ttf=36:*.toml=35"
###########################################################
set -x PATH $PATH ~/.bin
set -x PATH $PATH ~/.local/bin
set -x PATH $PATH ~/.local/bin/eww
set -x PATH $PATH ~/.local/bin/go/bin/
set -x PATH $PATH ~/.cargo/bin
alias work='$HOME/.bin/cleanup_after_start.sh'
alias pipe='$HOME/Active/color-scripts/color-scripts/./pipes2'
alias unlock='sudo rm /var/lib/pacman/db.lck' # remove pacman lock
alias play='ncmpcpp'
alias la='exa -a --color=always --group-directories-first' # all files and dirs

#####################################################################
#. ~/.config/fish/functions/noti.fish

# Starship theme switcher
function starship-theme
    set -l theme $argv[1]
    set -l theme_dir ~/.config/starship

    if test -f "$theme_dir/starship_$theme.toml"
        set -gx STARSHIP_CONFIG "$theme_dir/starship_$theme.toml"
    else if test -f "$theme_dir/$theme.toml"
        set -gx STARSHIP_CONFIG "$theme_dir/$theme.toml"
    else
        echo "Available themes:"
        for f in $theme_dir/*.toml
            basename $f .toml
        end
        return 1
    end

    echo "Switched Starship theme to: $theme"
    starship init fish | source
end
set -gx STARSHIP_CONFIG ~/.config/starship/onyx.toml

#############################################################

fzf --fish | source
starship init fish | source
zoxide init fish | source
