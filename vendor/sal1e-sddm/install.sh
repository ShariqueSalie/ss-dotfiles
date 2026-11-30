#!/usr/bin/env bash
# Fedora-only installer for the vendored SAL1E SDDM theme.
set -euo pipefail

green='\033[0;32m'
red='\033[0;31m'
cyan='\033[0;36m'
grey='\033[2;37m'
reset="\033[0m"

SHPATH=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
THEME_NAME="sal1e"
THEME_DIR="/usr/share/sddm/themes/$THEME_NAME"

die() {
    printf '%bERROR: %s%b\n' "$red" "$*" "$reset" >&2
    exit 1
}

install_dependencies() {
    command -v dnf >/dev/null 2>&1 || die "Fedora (dnf) is required to install SDDM dependencies."
    echo -e "${grey}Installing dependencies with dnf...${reset}"
    sudo dnf install -y sddm qt6-qtsvg qt6-qtvirtualkeyboard qt6-qtmultimedia
}

copy_files() {
    echo -e "${grey}Copying files to '$THEME_DIR'...${reset}"
    sudo mkdir -p "$THEME_DIR"
    sudo cp -rf "$SHPATH/." "$THEME_DIR/"
}

apply_theme() {
    echo -e "${grey}Editing '/etc/sddm.conf'...${reset}"
    local greeter_env="QML2_IMPORT_PATH=$THEME_DIR/components/,QT_IM_MODULE=qtvirtualkeyboard"
    if [[ -f /etc/sddm.conf ]]; then
        sudo cp -f /etc/sddm.conf /etc/sddm.conf.bkp
        echo -e "${green}Backup for SDDM config saved in '/etc/sddm.conf.bkp'${reset}"

        if grep -Pzq '\[Theme\]\nCurrent=' /etc/sddm.conf; then
            sudo sed -i "/^\\[Theme\\]$/{N;s/\\(Current=\\).*/\\1$THEME_NAME/;}" /etc/sddm.conf
        else
            printf '\n[Theme]\nCurrent=%s\n' "$THEME_NAME" | sudo tee -a /etc/sddm.conf
        fi

        if ! grep -Pzq 'InputMethod=qtvirtualkeyboard' /etc/sddm.conf; then
            printf '\n[General]\nInputMethod=qtvirtualkeyboard\n' | sudo tee -a /etc/sddm.conf
        fi

        if ! grep -Fq "GreeterEnvironment=$greeter_env" /etc/sddm.conf; then
            printf '\n[General]\nGreeterEnvironment=%s\n' "$greeter_env" | sudo tee -a /etc/sddm.conf
        fi
    else
        printf '[Theme]\nCurrent=%s\n\n[General]\nInputMethod=qtvirtualkeyboard\nGreeterEnvironment=%s\n' \
            "$THEME_NAME" "$greeter_env" | sudo tee /etc/sddm.conf
    fi
}

install_dependencies
copy_files
apply_theme
echo -e "\n${green}Theme successfully installed!${reset}"
