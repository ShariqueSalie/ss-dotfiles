#!/usr/bin/env bash
# SAL1E Theme Modern

# Set waybar
echo "/sal1e-modern;/sal1e-modern/default" > $HOME/.config/sal1e/settings/waybar-theme.sh
$HOME/.config/waybar/launch.sh &

# Set swaync
echo '@import "themes/modern/style.css";' > $HOME/.config/swaync/style.css
swaync-client -rs

# Set launcher
echo 'walker' > $HOME/.config/sal1e/settings/launcher

# Set walker theme
echo 'modern' > $HOME/.config/sal1e/settings/walker-theme

# Set Window Border
echo -e 'local name = "border-2.lua"\nload_variant(name,"windows")' > $HOME/.config/hypr/conf/window.lua

# Set rofi
echo '* { border-width: 2px; }' > $HOME/.config/sal1e/settings/rofi-border.rasi

echo ":: Theme set to Modern"