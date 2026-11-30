#!/usr/bin/env bash
# ------------------------------------------------------------
# Fedora power manager for ss-dotfiles
#
# Installs power-profiles-daemon, UPower and brightnessctl, keeps
# systemd-logind from handling the power key, and seeds the SAL1E
# power scripts for Hyprland/Quickshell.
#
# SELinux stays enabled and firewalld remains the firewall on Fedora.
#
# Options:
#   --dry-run        show what would happen, change nothing
#   --no-powermenu   skip installing sal1e-powermenu
#   --user NAME      user whose ~/.config/sal1e/scripts is seeded
# ------------------------------------------------------------
set -euo pipefail

REPO_BASE="${REPO_BASE:-https://raw.githubusercontent.com/ShariqueSalie/ss-dotfiles}"

DRY_RUN=false
INSTALL_POWERMENU=true
TARGET_USER="${SUDO_USER:-$(id -un)}"

while (($# > 0)); do
    case "$1" in
        --dry-run) DRY_RUN=true ;;
        --no-powermenu) INSTALL_POWERMENU=false ;;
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

say() { printf '\033[1;34m[power]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[power]\033[0m %s\n' "$*" >&2; }
ok() { printf '\033[1;32m[power]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[power]\033[0m %s\n' "$*" >&2; exit 1; }

run() {
    if $DRY_RUN; then
        printf '  would run: %s\n' "$*"
    else
        "$@"
    fi
}

[[ -f /etc/fedora-release ]] || { warn "not Fedora; skipping power manager setup"; exit 0; }

SUDO=""
if [[ $(id -u) -ne 0 ]]; then
    command -v sudo >/dev/null || die "root or sudo is required"
    SUDO="sudo"
fi

PACKAGES=(power-profiles-daemon upower brightnessctl)

say "installing ${PACKAGES[*]}"
if $DRY_RUN; then
    run $SUDO dnf install -y "${PACKAGES[@]}"
else
    if $SUDO dnf install -y "${PACKAGES[@]}"; then
        ok "power packages installed"
    else
        local_package_status=1
        for package in "${PACKAGES[@]}"; do
            if $SUDO dnf install -y "$package"; then
                :
            else
                warn "unavailable: $package"
            fi
        done
    fi
fi

say "enabling power-profiles-daemon.service"
if $DRY_RUN; then
    run $SUDO systemctl enable --now power-profiles-daemon.service
else
    $SUDO systemctl enable --now power-profiles-daemon.service ||
        warn "could not enable power-profiles-daemon.service"
fi

say "configuring the power key to open the power menu"
if $DRY_RUN; then
    printf '  would write: /etc/systemd/logind.conf.d/10-sal1e-powerkey.conf\n'
else
    run $SUDO mkdir -p /etc/systemd/logind.conf.d
    printf '[Login]\nHandlePowerKey=ignore\nHandlePowerKeyLongPress=ignore\n' |
        $SUDO tee /etc/systemd/logind.conf.d/10-sal1e-powerkey.conf >/dev/null
    $SUDO systemctl kill -s HUP systemd-logind ||
        warn "could not reload systemd-logind; reboot to apply the power-key change"
fi

REPO_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
fi
PAYLOAD="$REPO_DIR/dotfiles/.config/sal1e/scripts"
SCRIPT_TARGET="$TARGET_HOME/.config/sal1e/scripts"

if [[ -d "$PAYLOAD" ]]; then
    say "seeding SAL1E power scripts into $SCRIPT_TARGET"
    if $DRY_RUN; then
        printf '  would install: sal1e-power sal1e-power-menu\n'
    else
        mkdir -p "$SCRIPT_TARGET"
        install -m 755 "$PAYLOAD/sal1e-power" "$SCRIPT_TARGET/sal1e-power" 2>/dev/null || true
        install -m 755 "$PAYLOAD/sal1e-power-menu" "$SCRIPT_TARGET/sal1e-power-menu" 2>/dev/null || true
    fi
else
    warn "SAL1E script payload not found at $PAYLOAD"
fi

install_powermenu() {
    $INSTALL_POWERMENU || return 0
    if command -v sal1e-powermenu >/dev/null 2>&1; then
        ok "sal1e-powermenu already installed"
        return 0
    fi
    say "installing sal1e-powermenu from the vendored copy"
    if $DRY_RUN; then
        printf '  would download and run the vendored sal1e-powermenu installer\n'
        return 0
    fi
    local temp_dir
    temp_dir=$(mktemp -d -t sal1e-powermenu-XXXXXX)
    if curl -fsSL "$REPO_BASE/main/vendor/sal1e-powermenu/install.sh" \
            -o "$temp_dir/install.sh" && bash "$temp_dir/install.sh"; then
        ok "sal1e-powermenu installed"
    else
        warn "sal1e-powermenu could not be installed; the power button will use sal1e-power -p instead"
    fi
    rm -rf "$temp_dir"
}

install_powermenu

if $DRY_RUN; then
    say "done (dry run: nothing was changed)"
else
    say "done. Log out and back in to load the new power profile service."
fi
