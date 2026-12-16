#!/usr/bin/env bash

hyprlock
yzshell
nm-applet &
wl-paste --watch cliphist store &
poweralertd &
udiskie &
hypridle &
wayland-pipewire-idle-inhibit &
/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &
#hyprctl plugin load /usr/lib/libhyprbars.so
#if [ ! -z /tmp/install_plugins ]; then
#    terminal="$(yzconf get terminal)"
#    (
#        # sleep 5
#        exec $terminal -e yzshell-install-hyprland-plugins &
#    ) &
#    disown
#else
#    hyprpm reload &
#fi
