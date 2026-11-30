#!/usr/bin/env bash

# --------------------------------------------------------------
# Oh My Posh
# --------------------------------------------------------------

curl -s https://ohmyposh.dev/install.sh | bash -s -- -d ~/.local/bin

# --------------------------------------------------------------
# Vendored SAL1E helper apps
# --------------------------------------------------------------

bash "$repo_path/vendor/sal1e-dotfiles-settings/setup.sh"
bash "$repo_path/vendor/sal1e-quickshell-overview/install.sh"
bash "$repo_path/vendor/sal1e-dock/install.sh"
bash "$repo_path/vendor/sal1e-powermenu/install.sh"
bash "$repo_path/vendor/sal1e-walker/install.sh"

# --------------------------------------------------------------
# Hypr App Switcher
# --------------------------------------------------------------

bash <(curl -s https://raw.githubusercontent.com/anshifmonz/hypr-app-switcher/main/install.sh)

sal1e-walker add clipboard

# --------------------------------------------------------------
# Cursors
# --------------------------------------------------------------

source $repo_path/setup/_cursors.sh

# --------------------------------------------------------------
# Fonts
# --------------------------------------------------------------

source $repo_path/setup/_fonts.sh

# --------------------------------------------------------------
# Icons
# --------------------------------------------------------------

source $repo_path/setup/_icons.sh

# --------------------------------------------------------------
# Power button
# --------------------------------------------------------------

source $repo_path/setup/_powerkey.sh

# --------------------------------------------------------------
# Networking and Bluetooth
# --------------------------------------------------------------

# The desktop menu and the bar use NetworkManager and BlueZ. Enable both
# services so the bar and settings app work after a fresh Fedora install.
if command -v nmcli >/dev/null 2>&1; then
    sudo systemctl enable --now NetworkManager.service 2>/dev/null ||
        echo "warning: could not enable NetworkManager.service" >&2
fi
if command -v bluetoothctl >/dev/null 2>&1; then
    sudo systemctl enable --now bluetooth.service 2>/dev/null ||
        echo "warning: could not enable bluetooth.service" >&2
fi

# --------------------------------------------------------------
# Default web browser
# --------------------------------------------------------------

# Fedora installs Firefox (setup/packages/packages-fedora). Register it as the
# default handler so links from other apps open it too, not just SUPER+B.
if [ -f /usr/share/applications/firefox.desktop ]; then
    if command -v xdg-settings >/dev/null 2>&1; then
        xdg-settings set default-web-browser firefox.desktop >/dev/null 2>&1 ||
            echo "warning: could not set Firefox as the default browser" >&2
    fi
    if command -v xdg-mime >/dev/null 2>&1; then
        xdg-mime default firefox.desktop \
            x-scheme-handler/http x-scheme-handler/https \
            x-scheme-handler/about x-scheme-handler/unknown text/html \
            >/dev/null 2>&1 || true
    fi
fi

# --------------------------------------------------------------
# Create XDG Directories
# --------------------------------------------------------------

xdg-user-dirs-update

# --------------------------------------------------------------
# Login screen (dwm-s LightDM + slick-greeter)
# --------------------------------------------------------------

if [[ "${SAL1E_NO_GREETER:-0}" != "1" ]]; then
    bash "$repo_path/setup/install-greeter.sh" ||
        echo "warning: the LightDM greeter install failed; the desktop is still installed" >&2
fi