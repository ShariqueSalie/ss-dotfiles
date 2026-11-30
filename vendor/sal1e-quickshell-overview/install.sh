#!/usr/bin/env bash
#
# Install or update quickshell-overview
#

set -euo pipefail

REPO_URL="https://github.com/Shanu-Kumawat/quickshell-overview"
INSTALL_DIR="$HOME/.local/share/quickshell-overview"

if ! command -v git >/dev/null 2>&1; then
    echo ":: ERROR: git is required but not installed."
    exit 1
fi

if [ -d "$INSTALL_DIR/.git" ]; then
    echo ":: Updating quickshell-overview in $INSTALL_DIR"
    git -C "$INSTALL_DIR" pull --ff-only
    echo ":: Quickshell-overview updated successfully."
elif [ -d "$INSTALL_DIR" ]; then
    echo ":: ERROR: $INSTALL_DIR exists but is not a git repository."
    echo ":: Please remove or rename it and run this script again."
    exit 1
else
    echo ":: Cloning quickshell-overview into $INSTALL_DIR"
    mkdir -p "$(dirname "$INSTALL_DIR")"
    git clone "$REPO_URL" "$INSTALL_DIR"
    echo ":: Quickshell-overview installed successfully."
fi
