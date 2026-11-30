#!/usr/bin/env bash
#
# Uninstall quickshell-overview
#

set -euo pipefail

INSTALL_DIR="$HOME/.local/share/quickshell-overview"

if [ -d "$INSTALL_DIR" ]; then
    echo ":: Removing $INSTALL_DIR"
    rm -rf "$INSTALL_DIR"
    echo ":: Done."
else
    echo ":: Nothing to do: $INSTALL_DIR does not exist."
fi
