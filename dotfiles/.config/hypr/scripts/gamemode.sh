#!/usr/bin/env bash
#                                      __
#   ___ ____ ___ _  ___ __ _  ___  ___/ /__
#  / _ `/ _ `/  ' \/ -_)  ' \/ _ \/ _  / -_)
#  \_, /\_,_/_/_/_/\__/_/_/_/\___/\_,_/\__/
# /___/
#


sal1e_cache_folder="$HOME/.cache/sal1e/hyprland-dotfiles"

# Notifications
source "$HOME/.config/sal1e/scripts/sal1e-notification-handler"
APP_NAME="System"
NOTIFICATION_ICON="joystick"

if [ -f $HOME/.config/sal1e/settings/gamemode-enabled ]; then
  if [ -f $sal1e_cache_folder/restart-wpauto ]; then
    rm $sal1e_cache_folder/restart-wpauto
    $HOME/.config/sal1e/scripts/sal1e-wallpaper-automation &
  fi
  hyprctl reload
  rm $HOME/.config/sal1e/settings/gamemode-enabled
  notify_user --a "${APP_NAME}" \
            --i "${NOTIFICATION_ICON}" \
            --s "Gamemode deactivated" \
            --m "Animations and blur are now enabled."
else
  if [ -f $sal1e_cache_folder/wallpaper-automation ]; then
    touch $sal1e_cache_folder/restart-wpauto
    $HOME/.config/sal1e/scripts/sal1e-wallpaper-automation
  fi
  hyprctl eval "activate_gamemode()"
  touch $HOME/.config/sal1e/settings/gamemode-enabled
  notify_user --a "${APP_NAME}" \
          --i "${NOTIFICATION_ICON}" \
          --s "Gamemode activated" \
          --m "Animations and blur are now disabled."
fi