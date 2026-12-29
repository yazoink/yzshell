#!/usr/bin/env python

import chevron
from sys import argv, exit
from os import environ, path, listdir
import json
from sys import path as sys_path

sys_path.append(environ["YZSHELL_PYTHON_LIB_DIR"])
from configutils import get_config, write_config 


buf = None
files = []
templates = {}
cfg = get_config() | {argv[1]: argv[2]}

write_config(cfg)

if argv[1] == "music_dir":
    files = [
        ".config/mpd/mpd.conf",
        ".config/ncmpcpp/config"
    ]
elif argv[1] in ("terminal", "web_browser"):
    files = [
        "hyprland-vars.mustache.lua",
        "zshrc.mustache.lua"
    ]
elif argv[1] == "file_manager":
    files = ["hyprland-vars.mustache.lua"]
elif argv[1].startswith("xdg_"):
    files = [ ".config/user-dirs.dirs" ]
else:
    exit(0)

with open(path.join(
    environ["YZSHELL_TEMPLATES_DIR"], 
    "templates.json"
), "r") as f:
    buf = json.load(f)

for b in buf:
    if buf[b] in files:
        templates[b] = buf[b]

for t in templates:
    with open(path.join( # get rendered template
        environ["YZSHELL_TEMPLATES_DIR"], t
    ), "r") as f:
        buf = chevron.render(f, cfg)

    for d in listdir(environ["YZSHELL_TEMPLATE_CACHE_DIR"]): # write template
        with open(path.join(
            environ["YZSHELL_TEMPLATE_CACHE_DIR"],
            d, templates[t]
        ), "w") as f:
            f.write(buf)