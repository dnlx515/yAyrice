#!/usr/bin/env bash

THEME="$HOME/.config/rofi/config.rasi"

notify() { command -v notify-send >/dev/null && notify-send "Wi-Fi" "$1"; }

list_networks() {
    nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan no \
    | awk -F: '{
        inuse=$1; sig=$2; sec=$3; ssid=$4
        for (i=5; i<=NF; i++) ssid = ssid ":" $i
        if (ssid == "") next
        mark = (inuse == "*") ? "󰄬 " : "  "
        lock = (sec ~ /WPA|WEP/) ? " 󰌾" : ""
        printf "%s%s  %s%%%s\t%s\n", mark, ssid, sig, lock, ssid
    }'
}

main_menu() {
    {
        echo "󰖩  Wi-Fi"
        echo "󰤮  Disconnect"
        echo "󰐥  Wi-Fi Off"
        echo "󰑓  Rescan"
    } | rofi -dmenu -i -p "Network" -theme "$THEME" -theme-str 'window {width: 380px;} listview {lines: 4;}'
}

pick_network() {
    list_networks | rofi -dmenu -i -p "Wi-Fi" -theme "$THEME" -theme-str 'window {width: 420px;} listview {lines: 8;}'
}

connect_ssid() {
    local ssid="$1"
    if nmcli -t -f NAME connection show | grep -Fxq "$ssid"; then
        nmcli connection up id "$ssid" >/dev/null 2>&1 && notify "Connected to $ssid" || notify "Failed: $ssid"
        return
    fi
    local pass
    pass=$(rofi -dmenu -password -p "Password: $ssid" -theme "$THEME" -theme-str 'window {width: 380px;} listview {lines: 1;}')
    [ -z "$pass" ] && return
    nmcli device wifi connect "$ssid" password "$pass" >/dev/null 2>&1 \
        && notify "Connected to $ssid" || notify "Failed: $ssid"
}

disconnect_wifi() {
    local dev
    dev="$(nmcli -t -f DEVICE,TYPE,STATE device status | awk -F: '$2=="wifi" && $3=="connected" {print $1; exit}')"
    [ -z "$dev" ] && { notify "Not connected"; return; }
    nmcli device disconnect "$dev" >/dev/null 2>&1 && notify "Disconnected" || notify "Failed to disconnect"
}

case "$1" in
    list)
        sel=$(pick_network) || exit 0
        [ -z "$sel" ] && exit 0
        connect_ssid "$(printf '%s' "$sel" | cut -f2-)"
        ;;
    *)
        choice=$(main_menu) || exit 0
        case "$choice" in
            *Disconnect)   disconnect_wifi ;;
            *Wi-Fi\ Off)   nmcli radio wifi off ;;
            *Rescan)       nmcli device wifi rescan >/dev/null 2>&1; sleep 2; exec "$0" list ;;
            *Wi-Fi*)       exec "$0" list ;;
        esac
        ;;
esac
