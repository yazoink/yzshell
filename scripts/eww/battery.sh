#!/usr/bin/env bash

function main() {
    bat="$(ls /sys/class/power_supply | grep BAT | head -n 1)"
    
    if [[ "${bat}" == "" ]]; then
        eww -c "${YZSHELL_BAR_DIR}" update show_battery=false
        exit 0
    fi

    charging="$(cat "/sys/class/power_supply/${bat}/status")"
    if [[ "${charging}" == "Charging" ]]; then
        charging="true"
    else
        charging="false"
    fi

    eww -c "${YZSHELL_BAR_DIR}" update battery_charging=$charging
    cat "/sys/class/power_supply/${bat}/capacity"
}

main "${@}"