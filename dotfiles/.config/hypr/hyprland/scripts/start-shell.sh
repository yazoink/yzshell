#!/usr/bin/env bash

hyprlock
yzshell
nm-applet &
wl-paste --watch cliphist store &
poweralertd &
udiskie &
hypridle &
wayland-pipewire-idle-inhibit &
[[ "$(ls /sys/class/power_supply)" != "" ]] && cbatticon &
/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &