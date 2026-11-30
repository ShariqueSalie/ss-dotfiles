#!/usr/bin/env bash
# ------------------------------------------------------------
# Fedora programming environment for ss-dotfiles
#
# Fedora only. Uses dnf for RPM packages, pipx/cargo where appropriate,
# and installs the SAL1E Neovim config into the invoking user's home.
#
# Options:
#   --dry-run    show what would happen, change nothing
#   --minimal    skip IDEs/containers and extra language toolchains
#   --no-nvim    do not install the SAL1E Neovim configuration
#   --user NAME  user for user-level installs (default: SUDO_USER or current)
# ------------------------------------------------------------
set -euo pipefail

REPO_BASE="${REPO_BASE:-https://raw.githubusercontent.com/ShariqueSalie/ss-dotfiles}"

DRY_RUN=false
MINIMAL=false
INSTALL_NVIM=true
TARGET_USER="${SUDO_USER:-$(id -un)}"

while (($# > 0)); do
    case "$1" in
        --dry-run) DRY_RUN=true ;;
        --minimal) MINIMAL=true ;;
        --no-nvim) INSTALL_NVIM=false ;;
        --user)
            (($# >= 2)) || { echo "--user needs a value" >&2; exit 2; }
            TARGET_USER="$2"
            shift
            ;;
        -h|--help) sed -n '2,17p' "${BASH_SOURCE[0]:-$0}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

target_home=$(getent passwd "$TARGET_USER" 2>/dev/null | cut -d: -f6 || true)
if [[ -z "$target_home" ]]; then
    if [[ "$TARGET_USER" == "$(id -un)" ]]; then
        target_home="$HOME"
    else
        target_home="/home/$TARGET_USER"
    fi
fi
TARGET_HOME="$target_home"

say() { printf '\033[1;34m[dev]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[dev]\033[0m %s\n' "$*" >&2; }
ok() { printf '\033[1;32m[dev]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[dev]\033[0m %s\n' "$*" >&2; exit 1; }

run() {
    if $DRY_RUN; then
        printf '  would run: %s\n' "$*"
    else
        "$@"
    fi
}

[[ -f /etc/fedora-release ]] || { warn "not Fedora; skipping programming packages"; exit 0; }

SUDO=""
if [[ $(id -u) -ne 0 ]]; then
    command -v sudo >/dev/null || die "root or sudo is required"
    SUDO="sudo"
fi

CORE_PACKAGES=(
    git curl wget rsync jq
    make gcc gcc-c++ cmake ninja-build pkgconf-pkg-config
    python3 python3-pip python3-devel
    neovim vim zsh tmux fzf ripgrep fd-find bat eza btop fastfetch
    podman
)
EXTRA_PACKAGES=(nodejs npm golang rust cargo podman-compose)
FLATPAK_IDES=(com.visualstudio.code)

install_packages() {
    local packages=("${CORE_PACKAGES[@]}")
    $MINIMAL || packages+=("${EXTRA_PACKAGES[@]}")
    say "installing development packages with dnf"
    if $DRY_RUN; then
        run $SUDO dnf install -y "${packages[@]}"
        return 0
    fi
    if $SUDO dnf install -y "${packages[@]}"; then
        ok "development packages installed"
        return 0
    fi
    local package status=0
    for package in "${packages[@]}"; do
        if ! $SUDO dnf install -y "$package"; then
            warn "unavailable: $package"
            status=1
        fi
    done
    return "$status"
}

install_flatpak_ides() {
    $MINIMAL && return 0
    command -v flatpak >/dev/null 2>&1 || { warn "flatpak not installed; skipping IDE Flatpaks"; return 0; }
    local app
    for app in "${FLATPAK_IDES[@]}"; do
        if flatpak info "$app" >/dev/null 2>&1; then
            ok "$app already installed"
            continue
        fi
        say "installing Flatpak $app"
        if $DRY_RUN; then
            printf '  would run: flatpak remote-add --if-not-exists flathub ...\n'
            printf '  would run: flatpak install -y flathub %s\n' "$app"
        elif flatpak remote-add --if-not-exists flathub \
                https://dl.flathub.org/repo/flathub.flatpakrepo &&
             flatpak install -y flathub "$app"; then
            ok "$app installed"
        else
            warn "could not install $app"
        fi
    done
}

install_oh_my_posh() {
    if command -v oh-my-posh >/dev/null 2>&1; then
        ok "oh-my-posh already installed"
        return 0
    fi
    say "installing oh-my-posh into ~/.local/bin"
    if $DRY_RUN; then
        printf '  would run: curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d %s\n' "$TARGET_HOME/.local/bin"
        return 0
    fi
    mkdir -p "$TARGET_HOME/.local/bin"
    if curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d "$TARGET_HOME/.local/bin"; then
        ok "oh-my-posh installed"
    else
        warn "oh-my-posh install failed; the shell prompt may complain"
    fi
}

install_sal1e_nvim() {
    $INSTALL_NVIM || return 0
    local timestamp nvim_dir backup_dir temp_dir
    timestamp=$(date +%Y%m%d_%H%M%S)
    nvim_dir="$TARGET_HOME/.config/nvim"
    backup_dir="$TARGET_HOME/.backups/sal1e-nvim/$timestamp"

    if [[ -e "$nvim_dir" || -L "$nvim_dir" ]]; then
        say "backing up existing $nvim_dir to $backup_dir"
        if $DRY_RUN; then
            printf '  would run: mkdir -p %s && cp -a %s %s\n' "$backup_dir" "$nvim_dir" "$backup_dir"
        else
            mkdir -p "$backup_dir"
            cp -a "$nvim_dir" "$backup_dir/" || true
            rm -rf "$nvim_dir"
        fi
    fi

    say "installing SAL1E Neovim configuration from the vendored copy"
    if $DRY_RUN; then
        printf '  would download the vendored nvim config and run make install\n'
        return 0
    fi
    temp_dir=$(mktemp -d -t sal1e-nvim-XXXXXX)
    trap 'rm -rf "$temp_dir"' RETURN
    mkdir -p "$temp_dir/nvim"
    if curl -fsSL "$REPO_BASE/main/vendor/sal1e-nvim/Makefile" -o "$temp_dir/Makefile" &&
       curl -fsSL "$REPO_BASE/main/vendor/sal1e-nvim/nvim/init.vim" -o "$temp_dir/nvim/init.vim" &&
       make -C "$temp_dir" install; then
        ok "SAL1E Neovim configuration installed"
    else
        warn "SAL1E Neovim configuration could not be installed"
    fi
}

install_packages || warn "some development packages were unavailable"
install_flatpak_ides
install_oh_my_posh
install_sal1e_nvim

if $DRY_RUN; then
    say "done (dry run: nothing was changed)"
else
    say "done. Log out and back in so shell/PATH changes take effect."
fi
