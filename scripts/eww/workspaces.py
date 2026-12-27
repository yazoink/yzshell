#!/usr/bin/env python

import json
import subprocess
from os import environ
from sys import exit


def get_screen():
    monitors = json.loads(
        subprocess.run(
            "hyprctl monitors -j", shell=True, text=True, capture_output=True
        ).stdout.strip()
    )
    for m in monitors:
        if m["focused"] == True:
            return m["id"]


screen = get_screen()
wspaces = []

# get workspaces
wspaces = sorted(
    json.loads(
        subprocess.run(
            "hyprctl workspaces -j", shell=True, text=True, capture_output=True
        ).stdout.strip()
    ),
    key=lambda d: d["name"],
)

active_wspace = None
try:
    active_wspace = subprocess.run(
        "hyprctl activeworkspace -j | jq -r '.name'",
        shell=True,
        text=True,
        capture_output=True,
    ).stdout.strip()
except:
    active_wspace = wspaces[0]["name"]

keep = [
    "name",
    "monitor",
    "active"
]

for i in range(0, len(wspaces)):
    if wspaces[i]["name"] == active_wspace:
        wspaces[i]["active"] = True
    else:
        if "special" in wspaces[i]["name"]:
            wspaces.pop(i)
            continue
        wspaces[i]["active"] = False
    for key in list(wspaces[i].keys()):
        if key not in keep:
            wspaces[i].pop(key)

if len(wspaces) < 2:
    subprocess.run(
        f"""
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update show_workspaces=false
        """,
        shell=True
    )
    exit(0)

#print("wspaces: " + str(len(wspaces)))

subprocess.run(
    f"""
    eww -c {environ["YZSHELL_BAR_DIR"]} \\
        update workspace_data="{json.dumps(wspaces).replace("\"", "\\\"")}"
    eww -c {environ["YZSHELL_BAR_DIR"]} \\
        update show_workspaces=true
    """,
    shell=True,
)

#print(json.dumps(wspaces))