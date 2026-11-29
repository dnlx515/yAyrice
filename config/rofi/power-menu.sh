#!/bin/bash

THEME="$HOME/.config/rofi/power-menu.rasi"

chosen=$(printf '%s\n' \
    '󰗽  Logout' \
    '󰜉  Reboot' \
    '󰐥  Shutdown' |
    rofi -dmenu \
        -no-config \
        -i \
        -p "Power" \
        -theme "$THEME"
)

case "$chosen" in
    '󰗽  Logout')
        hyprctl dispatch exit
        ;;
    '󰜉  Reboot')
        systemctl reboot
        ;;
    '󰐥  Shutdown')
        systemctl poweroff
        ;;
esac
