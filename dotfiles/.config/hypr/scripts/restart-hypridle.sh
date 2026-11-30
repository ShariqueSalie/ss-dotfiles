#!/usr/bin/env bash

# Notifications
source "$HOME/.config/sal1e/scripts/sal1e-notification-handler"

killall hypridle
sleep 1
hypridle &

notify_user --a "Hypridle" \
        --s "Hypridle has been restarted." \
        --m ""
