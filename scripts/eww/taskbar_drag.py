#!/usr/bin/env python

import json
import subprocess
from sys import argv
from os import environ


if __name__ == "__main__":
    windows = json.loads(subprocess.run(
        ["eww", "-c", environ["YZSHELL_BAR_DIR"], "get", "windows"],
        text=True,
        capture_output=True
    ).stdout.strip())
    active_window = subprocess.run(
        ["eww", "-c", environ["YZSHELL_BAR_DIR"], "get", "active_window"],
        text=True,
        capture_output=True
    ).stdout.strip()
    print(json.dumps(windows, indent=2))
    i_1 = int(argv[1])
    i_2 = int(argv[2])
    print("i_1: " + str(i_1))
    print("i_2: " + str(i_2))

    windows[i_1]["index"] = i_2
    windows[i_2]["index"] = i_1

    if active_window == i_1:
        active_window = i_2
    elif active_window == i_2:
        active_window = i_1

    windows = sorted(windows, key=lambda x: x["index"])
    print(json.dumps(windows, indent=2))

    subprocess.run(f"""
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update windows="{json.dumps(windows).replace("\"", "\\\"")}"
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update active_window={active_window}
    """, shell=True)
    with open(environ["YZSHELL_TASKBAR_FILE"], "w") as f:
        json.dump(windows, f)