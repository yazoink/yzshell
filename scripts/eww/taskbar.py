#!/usr/bin/env python

import json
import subprocess
from os import environ, makedirs, path
from sys import exit

import gi

gi.require_version('Gtk', '3.0')
from gi.repository import Gtk

ICON_TITLE_REMAP = { 
    "zen": "zen-browser",
    "thunar": "folder",
    "Alacritty": "terminal",
    "imv": "image"
}
ID_KEY="stableId"


def get_hyprctl(cmd):
    return json.loads(subprocess.run(
        ["hyprctl", cmd, "-j"],
        text=True,
        capture_output=True
    ).stdout.strip())


def validate_icon_name(icon_name):
    if icon_name in ICON_TITLE_REMAP:
        return ICON_TITLE_REMAP[icon_name]
    icon_theme = Gtk.IconTheme.get_default()
    icon = icon_theme.lookup_icon(icon_name, 24, 0)
    if icon:
        return icon_name
    else:
        return "unknown"


def get_data():
    try:
        with open(environ["YZSHELL_TASKBAR_FILE"], "r") as f:
            return json.load(f)
    except:
        try:
            return json.loads(subprocess.run(
                ["eww", "-c", environ["YZSHELL_BAR_DIR"], "get", "windows"],
                text=True,
                capture_output=True
            ).stdout.strip())
        except:
            return []


def purge_closed(eww_data, hyprctl_data):
    r = []
    current_wins = \
        [d.get(ID_KEY) for d in hyprctl_data if ID_KEY in d]
    for d in eww_data:
        if d[ID_KEY] in current_wins:
            r.append(d)
    return r


def append_new(eww_data, hyprctl_data):
    i = 0
    current_wins = []
    for i in range(0, len(eww_data)):
        eww_data[i]["index"] = i
        current_wins = \
            [d.get(ID_KEY) for d in eww_data if ID_KEY in d] # current windows in eww eww_data
        i += 1
    for c in hyprctl_data:
        if c[ID_KEY] not in current_wins:
            #minimized = False
            #if "minimized" in c["tags"]:
            #    minimized = True
            eww_data.append({
                "index": i,
                "title": c["initialTitle"],
                "icon": validate_icon_name(c["initialClass"]),
                "address": c["address"],
                "minimized": False,
                ID_KEY: c[ID_KEY]
            })
            i += 1
    return eww_data


def get_active_win(eww_data):
    active_win_index = -1
    try:
        active_win_id = get_hyprctl("activewindow")[ID_KEY]
    except:
        active_win_id = None
    
    for c in eww_data:
        if c[ID_KEY] == active_win_id:
            return c["index"]


if __name__ == "__main__":
    eww_data = get_data()
    hyprctl_data = get_hyprctl("clients")

    if len(hyprctl_data) < 1:
        subprocess.run(
            f"""
            eww -c {environ["YZSHELL_BAR_DIR"]} \\
                update windows="[]"
            """,
            shell=True,
        )
        exit(0)

    eww_data = append_new(
        purge_closed(eww_data, hyprctl_data),
        hyprctl_data
    )

    subprocess.run(
        f"""
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update active_window={get_active_win(eww_data)}
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update windows="{json.dumps(eww_data).replace("\"", "\\\"")}"
        """,
        shell=True,
    )

    d = path.dirname(environ["YZSHELL_TASKBAR_FILE"])
    if path.exists(d) == False:
        makedirs(d)
    with open(environ["YZSHELL_TASKBAR_FILE"], "w") as f:
        json.dump(eww_data, f)

    #print(json.dumps(eww_data))
