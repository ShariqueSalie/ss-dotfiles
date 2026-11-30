# -----------------------------------------------------
# ALIASES
# -----------------------------------------------------

# -----------------------------------------------------
# General
# -----------------------------------------------------
alias ..='cd ..'
alias c='clear'
alias nf='fastfetch'
alias pf='fastfetch'
alias ff='fastfetch'
alias ls='eza -a --icons=always'
alias ll='eza -al --icons=always'
alias lt='eza -a --tree --level=1 --icons=always'
alias shutdown='~/.config/sal1e/scripts/sal1e-power -p'
alias v='$EDITOR'
alias vim='$EDITOR'
alias wifi='nmtui'
alias apps='~/.config/sal1e/bin/sal1e-apps'
alias screenshot='~/.config/sal1e/bin/sal1e-screenshot'
alias updates='~/.config/sal1e/scripts/sal1e-install-system-updates'
alias filemanager='~/.config/sal1e/settings/filemanager'
alias autostart='~/.config/sal1e/scripts/sal1e-autostart'
alias lock='hyprlock'
alias clock='tty-clock'
alias system='~/.config/sal1e/settings/systemmonitor'
alias quick='~/.config/sal1e/bin/sal1e-quicklinks'
alias wallpaper='~/.config/sal1e/bin/sal1e-wallpaper'
alias settings='sal1e-dotfiles-settings com.sali3.dotfiles'

# -----------------------------------------------------
# SAL1E Apps
# -----------------------------------------------------
alias sal1e='qs ipc call welcome toggle'
alias sal1e-settings='qs -p ~/.local/share/sal1e-dotfiles-settings/quickshell ipc call settings toggle'
alias sal1e-calendar='qs ipc call calendar toggle'
alias sal1e-hyprland='flatpak run com.sal1e.hyprlandsettings'
alias sal1e-sidebar='qs ipc call sidebar toggle'

# -----------------------------------------------------
# Git
# -----------------------------------------------------
alias gs="git status"
alias ga="git add"
alias gc="git commit -m"
alias gp="git push"
alias gpl="git pull"
alias gst="git stash"
alias gsp="git stash; git pull"
alias gfo="git fetch origin"
alias gcheck="git checkout"
alias gcredential="git config credential.helper store"

# -----------------------------------------------------
# Scripts
# -----------------------------------------------------
alias ascii='~/.config/sal1e/scripts/figlet.sh'

# -----------------------------------------------------
# System
# -----------------------------------------------------
alias update-grub='sudo grub-mkconfig -o /boot/grub/grub.cfg'
