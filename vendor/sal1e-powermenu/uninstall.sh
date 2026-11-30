#!/usr/bin/env bash
set -euo pipefail

BIN_DIR="$HOME/.local/bin"
INSTALL_DIR="$HOME/.local/share/sal1e-powermenu"

rm -f "$BIN_DIR/sal1e-powermenu"
rm -rf "$INSTALL_DIR"
echo ":: sal1e-powermenu removed."
