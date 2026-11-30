#!/usr/bin/env bash
# SAL1E Theme Glass

# Set waybar
echo "/sal1e-transparent-centered;/sal1e-transparent-centered/default" > $HOME/.config/sal1e/settings/waybar-theme.sh
$HOME/.config/waybar/launch.sh &

# Set swaync
echo '@import "themes/glass/style.css";' > $HOME/.config/swaync/style.css
swaync-client -rs

# Set launcher
echo 'rofi' > $HOME/.config/sal1e/settings/launcher

# Set walker theme
echo 'glass' > $HOME/.config/sal1e/settings/walker-theme

# Set Window Border
echo -e 'local name = "transparent.lua"\nload_variant(name,"windows")' > $HOME/.config/hypr/conf/window.lua

# Set rofi
echo '* { border-width: 1px; }' > $HOME/.config/sal1e/settings/rofi-border.rasi

echo ":: Theme set to Transparent"