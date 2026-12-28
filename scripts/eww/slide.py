#!/usr/bin/env python

from sys import argv
import subprocess

transitions = {
    "horizontal": ["slideleft", "slideright"],
    "vertical": ["slideup", "slidedown"],
}

current = argv[1]
next = argv[2]
eww_var = argv[3]

orientation = "horizontal"

if len(argv) > 4:
    if argv[4] == "vertical":
        orientation = "vertical"

t = None

if current < next:
    t = transitions[orientation][0]
else:
    t = transitions[orientation][1]

subprocess.run(
    f'''eww update stack_transition_{orientation}="{t}"
    eww update {eww_var}={next}''', 
    shell=True
)