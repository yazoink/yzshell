#!/usr/bin/env python

from sys import argv, exit
import subprocess

def update_eww(var, val, confirm=False):
    val = str(val)
    l = len(val)
    if var == "reminder_year":
        if l < 4:
            val = str(int(val))
    else:
        if var == "reminder_day" and confirm == True and l < 2:
            val = "0" + val
        elif l > 2:
            val = str(int(val))
    subprocess.run(
        f"eww update {var}='{val}'",
        shell=True
    )

def update_current_year():
    from datetime import datetime
    year = datetime.now().strftime("%Y")
    update_eww(var, year)
    exit(0)

if __name__ == "__main__":
    var = argv[1]
    val = argv[2]
    min = int(argv[3])
    max = int(argv[4])
    confirm = False
    i = None

    if "confirm" in argv:
        confirm = True

    if val == "":
        if confirm == True:
            update_eww(var, 0, confirm)
        exit(0)

    try:
        i = int(val)
    except:
        update_eww(var, 0, confirm)
        exit(0)

    if i < min:
        if var == "reminder_year":
            update_current_year()
        else:
            update_eww(var, min, confirm)
    elif i >= max:
        if var == "reminder_year":
            update_current_year()
        else:
            update_eww(var, max - 1, confirm)
    else:
        update_eww(var, val, confirm)