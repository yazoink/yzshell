hl.bind("SUPER + Return", hl.dsp.exec_cmd(terminal), { description = "Open terminal" })

browser_cmd = web_browser
if web_browser == "zen-browser" then
	browser_cmd = web_browser .. " -P '" .. zen_profile .. "'"
end

hl.bind("SUPER + W", hl.dsp.exec_cmd(browser_cmd), { description = "Open browser" })
hl.bind("SUPER + E", hl.dsp.exec_cmd(file_manager), { description = "Open file manager" })
hl.bind("SUPER + R", hl.dsp.exec_cmd("wofi --show run"), { description = "Open run launcher" })
hl.bind("SUPER + B", hl.dsp.exec_cmd(terminal .. " -e yzbinds"), { description = "Show keybinds" })
hl.bind("SUPER + SHIFT + L", hl.dsp.exec_cmd("hyprlock"), { description = "Lock screen", submap_universal = true })


-- yzshell
hl.bind("SUPER + N", hl.dsp.exec_cmd("yzshell cmd toggle_night_mode"), { description = "Toggle night mode" })
hl.bind(
	"SUPER + SHIFT + R",
	hl.dsp.exec_cmd("yzshell reload"),
	{ description = "Reload yzshell", submap_universal = true }
)
hl.bind("SUPER + P", hl.dsp.exec_cmd("yzwidgets toggle control_center"), { description = "Open start menu" })
hl.bind("SUPER + Space", hl.dsp.exec_cmd("yzwidgets toggle control_center"), { description = "Open start menu" })
hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("yzwidgets toggle calendar"), { description = "Open calendar widget" })
hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("yzwidgets toggle power"), { description = "Open power menu" })
hl.bind(
	"SUPER + SHIFT + A",
	hl.dsp.exec_cmd("yzwidgets toggle settings"),
	{ description = "Open yzshell appearance settings" }
)
hl.bind("SUPER + Tab", hl.dsp.exec_cmd("yzwidgets toggle workspaces"), { description = "Open workspaces widget" })
hl.bind("SUPER + C", hl.dsp.exec_cmd("yzpicker"), { submap_universal = true, description = "Open colour picker" })
hl.bind(
	"SUPER + S",
	hl.dsp.exec_cmd("yzshot -m select"),
	{ submap_universal = true, description = "Take selective screenshot" }
)
hl.bind(
	"SUPER + CTRL + S",
	hl.dsp.exec_cmd("yzshot -m full"),
	{ submap_universal = true, description = "Take full screenshot" }
)
hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("yzwidgets toggle screenshot"), { description = "Open screenshot widget" })
hl.bind(
	"SUPER + SHIFT + B",
	hl.dsp.exec_cmd("yzshell reload bar"),
	{ submap_universal = true, description = "Reload bar" }
)
hl.bind(
	"SUPER + SHIFT + E",
	hl.dsp.exec_cmd("yzshell reload widgets"),
	{ submap_universal = true, description = "Reload widgets" }
)
hl.bind(
	"SUPER + SHIFT + D",
	hl.dsp.exec_cmd("yzshell cmd toggle_dnd"),
	{ submap_universal = true, description = "Toggle do-not-disturb" }
)
hl.bind(
	"SUPER + SHIFT + I",
	hl.dsp.exec_cmd("yzshell cmd toggle_idle_inhib"),
	{ submap_universal = true, description = "Toggle idle inhibitor" }
)

hl.define_submap("control_center", function()
	hl.bind("escape", hl.dsp.exec_cmd("yzwidgets close"))
	hl.bind("up", hl.dsp.exec_cmd("yzwidgets cmd search_selected prev"))
	hl.bind("down", hl.dsp.exec_cmd("yzwidgets cmd search_selected next"))
	hl.bind("SUPER + P", hl.dsp.exec_cmd("yzwidgets close"))
end)

hl.define_submap("calendar", function()
	hl.bind("escape", hl.dsp.exec_cmd("yzwidgets close"))
	hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("yzwidgets close"))
end)

hl.define_submap("power", function()
	hl.bind("escape", hl.dsp.exec_cmd("yzwidgets close"))
	hl.bind("l", hl.dsp.exec_cmd("yzwidgets close; yzlock -g 0"))
	hl.bind("s", hl.dsp.exec_cmd("systemctl shutdown"))
	hl.bind("r", hl.dsp.exec_cmd("systemctl reboot"))
	hl.bind("e", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.exit()'"))
	hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("yzwidgets close"))
end)

hl.define_submap("screenshot", function()
	hl.bind("escape", hl.dsp.exec_cmd("yzwidgets close"))
	hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("yzwidgets close"))
end)

hl.define_submap("settings", function()
	hl.bind("escape", hl.dsp.exec_cmd("yzwidgets close"))
	hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd("yzwidgets close"))
end)