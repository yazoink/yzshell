#!/usr/bin/env bash

volume=$(amixer sget Master | awk -F '[^0-9]+' '/Left:/{print $3}')

if [[ "${1}" == "update" ]]; then
    eww -c "${YZSHELL_BAR_DIR}" update volume_value=$volume
fi

if amixer get Master | grep -q '\[off\]'; then
    echo ""
elif [[ $volume -lt 30 ]]; then
    echo ""
elif [[ $volume -lt 60 ]]; then
    echo ""
elif [[ $volume -lt 80 ]]; then
    echo ""
else
    echo ""
fi