#!/usr/bin/env bash
# Install the power menu from this vendored copy.
set -euo pipefail

SOURCE_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
INSTALL_DIR="$HOME/.local/share/sal1e-powermenu"
BIN_DIR="$HOME/.local/bin"

if ! command -v qs >/dev/null 2>&1; then
    echo ":: WARNING: quickshell (qs) is not installed. The power menu needs it to run."
fi

mkdir -p "$INSTALL_DIR" "$BIN_DIR"
cp -a "$SOURCE_DIR/." "$INSTALL_DIR/"
ln -sf "$INSTALL_DIR/bin/sal1e-powermenu" "$BIN_DIR/sal1e-powermenu"

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
        echo ":: WARNING: $BIN_DIR is not in your PATH. Add ~/.local/bin to it."
        ;;
esac

echo ":: sal1e-powermenu installed. Start it with: sal1e-powermenu"
