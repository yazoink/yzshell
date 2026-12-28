#!/usr/bin/env python

from sys import argv, exit
import subprocess

SETTINGS = {
    "wallpaper": "settings_show_wallpapers",
    "colourscheme": "settings_show_colourschemes",
    "font selection": "settings_show_fonts",
    "weather preferences": "settings_show_weather",
    "profile image": "settings_show_pfp",
    "directories": "settings_show_dirs",
    "commands": "settings_show_cmds"
}

def update_eww(var, val):
    subprocess.run(
        f"eww update {var}={val}",
        shell=True
    )

def enable_all():
    update_eww("settings_no_results", "false")
    for s in SETTINGS:
        update_eww(SETTINGS[s], "true")

if __name__ == "__main__":
    stats = {}
    if len(argv) < 2:
        enable_all()
        exit(0)
    qry = argv[1].strip().lower()
    if qry == "":
        enable_all()
        exit(0)
    else:
        selected = []
        for s in SETTINGS:
            if s.startswith(qry):
                selected.append(s)
        if len(selected) < 1:
            update_eww("settings_no_results", "true")
        else:
            update_eww("settings_no_results", "false")
        for s in SETTINGS:
            if s in selected:
                update_eww(SETTINGS[s], "true")
            else:
                update_eww(SETTINGS[s], "false")