#!/usr/bin/env bash
# Fedora-only bootstrap for the vendored dotfiles settings app.
set -euo pipefail

SOURCE_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
INSTALL_DIR="$HOME/.local/share/sal1e-dotfiles-settings"
BIN_DIR="$HOME/.local/bin"

info() { echo ":: $*"; }
die() { echo ":: ERROR: $*" >&2; exit 1; }

command -v dnf >/dev/null 2>&1 || die "Fedora (dnf) is required"
sudo dnf install -y git make jq gawk curl gum

mkdir -p "$INSTALL_DIR" "$BIN_DIR" "$HOME/.local/demo"
cp -a "$SOURCE_DIR/." "$INSTALL_DIR/"
make -C "$INSTALL_DIR" install
cp "$SOURCE_DIR/demo/settings.json" "$HOME/.local/demo/settings.json"

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
        info "$BIN_DIR is not in your PATH. Add it in your shell profile."
        export PATH="$BIN_DIR:$PATH"
        ;;
esac

info "sal1e-dotfiles-settings installed. Start it with: sal1e-dotfiles-settings"
