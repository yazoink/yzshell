-- performance mode on fullscreen
hl.on("window.fullscreen", function(w)
	local game_mode = (hl.get_config("animations.enabled") == false)

	hl.exec_cmd("hyprctl reload")

	if game_mode or w.fullscreen ~= 2 then return end

	hl.config({
		general = {
			gaps_in = 0,
			gaps_out = 0, -- Disable gaps
			border_size = 0,
		},
		animations = {
			enabled = false, -- Disable animations
			-- borderangle = { enabled = false },
		},
		-- Disable blur, shadow and window rounding
		decoration = {
			shadow = { enabled = false },
			blur = { enabled = false },
			rounding = 0,
			active_opacity = 1,
			inactive_opacity = 1,
			fullscreen_opacity = 1,
		},
	})
end)

hl.on("monitor.added", function(m)
	hl.exec_cmd("yzbar open " .. tostring(m.name))
end)

hl.on("monitor.removed", function(m)
	hl.exec_cmd("yzbar close " .. tostring(m.name))
end)

-- reset submap on reload
hl.on("config.reloaded", function()
	hl.dsp.submap("reset")
end)

hl.on("window.update_state", function(w, s)
	if w.floating == true then
		local m = hl.get_active_monitor()
		local width = math.ceil((m.width) * 0.55)
    	local height = math.ceil((m.height) * 0.65)
    	hl.dispatch(hl.dsp.window.resize({ window = w, x = width, y = height })) 
    	hl.dispatch(hl.dsp.window.center({ window = w }))
	end
end)

hl.on("workspace.active", function()
	hl.exec_cmd("yzbar cmd update_workspaces")
end)

hl.on("window.active", function()
	hl.exec_cmd("yzbar cmd update_windows")
end)