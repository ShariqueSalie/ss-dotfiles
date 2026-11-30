#!/usr/bin/env bash
# ------------------------------------------------------------
# Fedora NVIDIA driver setup for ss-dotfiles
#
# Uses the same Fedora package ID as ss-arch: akmod-nvidia.
# Enables RPM Fusion nonfree and installs the CUDA/32-bit runtime
# pieces needed by Steam and Proton.
#
# Options:
#   --dry-run        show what would happen, change nothing
#   --enable-repos   approve RPM Fusion nonfree without asking
# ------------------------------------------------------------
set -euo pipefail

DRY_RUN=false
REPOS_APPROVED=false

while (($# > 0)); do
    case "$1" in
        --dry-run) DRY_RUN=true ;;
        --enable-repos) REPOS_APPROVED=true ;;
        -h|--help) sed -n '2,14p' "${BASH_SOURCE[0]:-$0}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

say() { printf '\033[1;34m[nvidia]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[nvidia]\033[0m %s\n' "$*" >&2; }
ok() { printf '\033[1;32m[nvidia]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[nvidia]\033[0m %s\n' "$*" >&2; exit 1; }

run() {
    if $DRY_RUN; then
        printf '  would run: %s\n' "$*"
    else
        "$@"
    fi
}

[[ -f /etc/fedora-release ]] || { warn "not Fedora; skipping NVIDIA setup"; exit 0; }

SUDO=""
if [[ $(id -u) -ne 0 ]]; then
    command -v sudo >/dev/null || die "root or sudo is required"
    SUDO="sudo"
fi

release=$(rpm -E '%fedora' 2>/dev/null || true)
if [[ -z "$release" || ! "$release" =~ ^[0-9]+$ ]]; then
    # shellcheck disable=SC1091
    release=$(. /etc/os-release && printf '%s' "${VERSION_ID%%.*}")
fi

PACKAGES=(akmod-nvidia xorg-x11-drv-nvidia-cuda xorg-x11-drv-nvidia-libs.i686)

if ! $REPOS_APPROVED; then
    if { : >/dev/tty; } 2>/dev/null; then
        printf 'Enable RPM Fusion nonfree for NVIDIA drivers? [y/N] ' >/dev/tty
        read -r answer </dev/tty || answer=""
        case "$answer" in
            y|Y|yes|YES) ;;
            *) warn "declined; NVIDIA drivers were not installed"; exit 0 ;;
        esac
    else
        warn "re-run with --enable-repos to install NVIDIA drivers"
        exit 0
    fi
fi

say "enabling RPM Fusion nonfree"
run $SUDO dnf install -y \
    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${release}.noarch.rpm" ||
    die "could not enable RPM Fusion nonfree"

say "installing ${PACKAGES[*]}"
if $DRY_RUN; then
    run $SUDO dnf install -y "${PACKAGES[@]}"
else
    if $SUDO dnf install -y "${PACKAGES[@]}"; then
        ok "NVIDIA driver packages installed"
    else
        for package in "${PACKAGES[@]}"; do
            $SUDO dnf install -y "$package" || warn "unavailable: $package"
        done
    fi
fi

ENV_FILE="$HOME/.config/hypr/conf/environment.conf"
say "writing NVIDIA environment into $ENV_FILE"
if $DRY_RUN; then
    printf '  would write LIBVA_DRIVER_NAME and __GLX_VENDOR_LIBRARY_NAME\n'
else
    mkdir -p "$(dirname "$ENV_FILE")"
    grep -v -E 'LIBVA_DRIVER_NAME|__GLX_VENDOR_LIBRARY_NAME' "$ENV_FILE" >"$ENV_FILE.tmp" 2>/dev/null || true
    printf 'env = LIBVA_DRIVER_NAME,nvidia\nenv = __GLX_VENDOR_LIBRARY_NAME,nvidia\n' >>"$ENV_FILE.tmp"
    mv -f "$ENV_FILE.tmp" "$ENV_FILE"
fi

say "done. Reboot so akmods rebuilds the NVIDIA modules for the running kernel."
