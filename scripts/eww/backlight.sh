#!/usr/bin/env bash

if compgen -G "/sys/class/backlight/*" >/dev/null; then
    eww -c "${YZSHELL_BAR_DIR}" update show_backlight=true
    brightnessctl get
else
    eww -c "${YZSHELL_BAR_DIR}" update show_backlight=false
fi