#!/usr/bin/env python

import json
import subprocess
from sys import exit
from os import environ

import gi

gi.require_version('Gtk', '3.0')
from gi.repository import Gtk

ICON_TITLE_REMAP = { 
    "zen": "zen-browser",
    "thunar": "folder"
}


def get_hyprctl(cmd):
    return json.loads(subprocess.run(
        ["hyprctl", cmd, "-j"],
        text=True,
        capture_output=True
    ).stdout.strip())


def get_data():
    try:
        return json.loads(subprocess.run(
            [
                "eww", "-c", 
                environ["YZSHELL_BAR_DIR"], 
                "get", "windows"
            ],
            text=True,
            capture_output=True
        ).stdout.strip())
    except:
        exit(1)


def validate_icon_name(icon_name):
    if icon_name in ICON_TITLE_REMAP:
        return ICON_TITLE_REMAP[icon_name]
    icon_theme = Gtk.IconTheme.get_default()
    icon = icon_theme.lookup_icon(icon_name, 24, 0)
    if icon:
        return icon_name
    else:
        return "unknown"


if __name__ == "__main__":
    data = []

    clients = get_hyprctl("clients")
    if len(clients) < 1:
        subprocess.run(
            f"""
            eww -c {environ["YZSHELL_BAR_DIR"]} \\
                update windows="[]"
            """,
            shell=True,
        )
        exit(0)
    active_win = get_hyprctl("activewindow")["address"]
    for c in clients:
        active = False
        if c["address"] == active_win:
            active = True
        data.append({
            "title": c["title"],
            "icon": validate_icon_name(c["initialClass"]),
            "address": c["address"],
            "active": active
        })

    subprocess.run(
        f"""
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update windows="{json.dumps(data).replace("\"", "\\\"")}"
        """,
        shell=True,
    )

    #print(json.dumps(data))
