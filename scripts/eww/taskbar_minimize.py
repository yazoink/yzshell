#!/usr/bin/env python

import subprocess
import json
from os import environ, path, makedirs
from sys import argv

ID_KEY="stableId"


def get_eww_data():
    return json.loads(subprocess.run(
        ["eww", "-c", environ["YZSHELL_BAR_DIR"], "get", "windows"],
        text=True,
        capture_output=True
    ).stdout.strip())


if __name__ == "__main__":
    eww_data = get_eww_data()
    index = "-1"

    for i in range(0, len(eww_data)):
        if eww_data[i][ID_KEY] == argv[1]:
            if eww_data[i]["minimized"] == True:
                index = str(eww_data[i]["index"])
                eww_data[i]["minimized"] = False
                subprocess.run(f"""
                    hyprctl eval 'hl.dispatch(hl.dsp.window.move({{ workspace = hl.get_active_workspace(), window = "stableid:{eww_data[i][ID_KEY]}" }}))'
                    hyprctl eval 'hl.dispatch(hl.dsp.window.clear_tags({{ window = "stableid:{eww_data[i][ID_KEY]}" }}))'
                """, shell=True)
            else:
                eww_data[i]["minimized"] = True
                subprocess.run(f"""
                    eww -c {environ["YZSHELL_BAR_DIR"]} \\
                        update active_window=-1
                    hyprctl eval 'hl.dispatch(hl.dsp.window.tag({{ tag = "minimized", window = "stableid:{eww_data[i][ID_KEY]}" }}))'
                    hyprctl eval 'hl.dispatch(hl.dsp.window.move({{ workspace = "special:minimized", window = "stableid:{eww_data[i][ID_KEY]}", follow = false }}))'
                """, shell=True)
            break

    subprocess.run(
        f"""
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update windows="{json.dumps(eww_data).replace("\"", "\\\"")}"
        eww -c {environ["YZSHELL_BAR_DIR"]} \\
            update active_window={index}
        """,
        shell=True,
    )

    d = path.dirname(environ["YZSHELL_TASKBAR_FILE"])
    if path.exists(d) == False:
        makedirs(d)
    with open(environ["YZSHELL_TASKBAR_FILE"], "w") as f:
        json.dump(eww_data, f)
