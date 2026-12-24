local ht = require("hyprtoolkit")

local wb1 = ht.color(window_button1)
local wb2 = ht.color(window_button2)
local wb3 = ht.color(window_button3)
local unfocused = ht.color(surface4)
local unfocused_btn = ht.color(surface2)
local bg = ht.color(background)
local fg = ht.color(foreground)

local bar_height = 44

local function fill()
	return ht.dynamic_size(ht.HT_SIZE_PERCENT, ht.HT_SIZE_PERCENT, 1, 1)
end

local function button(colour, on_click)
	local btn = ht.RectangleBuilder
		.begin()
		:color(colour)
		:size(ht.dynamic_size(ht.HT_SIZE_ABSOLUTE, ht.HT_SIZE_ABSOLUTE, 16, 16))
		:rounding(4)
		:commence()
	btn:set_receives_mouse(true)
	btn:set_mouse_button(function(mouse_button, pressed)
		if mouse_button == ht.MOUSE_BUTTON_LEFT then
			if pressed then
				on_click()
			end
		end
	end)
	return btn
end

local function filler()
	return ht.RectangleBuilder.begin()
		:color(bg)
		:size(ht.dynamic_size(ht.HT_SIZE_ABSOLUTE, ht.HT_SIZE_ABSOLUTE, 6, 0))
		:rounding(100)
		:commence()
end

hl.decoration.register("titlebar", {
	edge = "top",
	size = bar_height,
	priority = 10001,
	--layer = "over",

	create = function(deco)
		local window = deco.window

		local bar = ht.RectangleBuilder
			.begin()
			:rounding({
				top_left = 19, -- set to 19 instead of 16 bc rounding_power doesn't apply
				top_right = 19,
				bottom_left = 0,
				bottom_right = 0,
			})
			:size(fill())
			:color(bg)
			:commence()

		local container = ht.NullBuilder.begin():size(fill()):commence()
		container:set_grow(true)

		local buttons = ht.RowLayoutBuilder.begin():gap(8):size(fill()):commence()

		-- everything left of the buttons: shows the title, drags the window
		local drag_area = ht.NullBuilder.begin():size(fill()):commence()
		drag_area:set_grow(true)
		drag_area:set_receives_mouse(true)
		drag_area:set_mouse_button(function(mouse_button, pressed)
			if pressed and mouse_button == ht.MOUSE_BUTTON_LEFT then
				deco:drag()
			end
		end)
		--drag_area:set_position_flag(ht.HT_POSITION_FLAG_HCENTER, true)

		local function get_title_size()
			return ht.vec2(math.floor(window.size.x * 0.3), window.size.y)
		end

		local title = ht.TextBuilder.begin()
			:text(window.title)
			:font_size(ht.font_size(ht.HT_FONT_ABSOLUTE, 11))
			--:font_family("sans")
			:font_family("sans Bold")
			:color(window.active and fg or unfocused)
			:size(fill())
			:clamp_size(ht.vec2(math.floor(window.size.x * 0.3), window.size.y))
			:commence()
		--title:set_grow(true)
		title:set_position_flag(ht.HT_POSITION_FLAG_CENTER, true)
		drag_area:add_child(title)

		local button_2 = button(window.active and wb2 or unfocused_btn, function()
			-- Toggle floating
			hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
			-- Get active window
			local w = hl.get_active_window()
			if not w then return end
			-- Handle list if returned
			if w[1] then w = w[1] end
			-- Get active monitor
			local m = hl.get_active_monitor()
			if not m then return end
			-- Handle list if returned
			if m[1] then m = m[1] end
			-- Calculate half the screen size
			local width = math.ceil((m.width) * 0.55)
			local height = math.ceil((m.height) * 0.65)
			-- If the window is floating now, resize and center it
			if w.floating then
				hl.dispatch(hl.dsp.window.resize({ x = width, y = height })) 
				hl.dispatch(hl.dsp.window.center())
			end
		end)
		local button_3 = button(window.active and wb3 or unfocused_btn, function()
			hl.dispatch(hl.dsp.window.fullscreen({
				mode = "maximized",
				action = "toggle",
				window = window,
			}))
		end)
		local button_1 = button(window.active and wb1 or unfocused_btn, function()
			hl.dispatch(hl.dsp.window.close({ window = window }))
		end)

		buttons:add_child(filler())
		buttons:add_child(button_1)
		buttons:add_child(button_2)
		buttons:add_child(button_3)

		container:add_child(buttons)
		container:add_child(drag_area)

		bar:add_child(container)
		deco.root:add_child(bar)

		-- keep the title up to date
		deco:on("window.title", function(w)
			if w == window then
				title:set_text(w.title)
				title:rebuild()
					:clamp_size(get_title_size())
					:commence()
			end
		end)

		-- change title and button colours on focus
		deco:on("window.active", function(w, _)
			title:rebuild()
				:clamp_size(get_title_size())
				:commence()
			if window == w then
				title:rebuild():color(fg):commence()
				button_1:rebuild():color(wb1):commence()
				button_2:rebuild():color(wb2):commence()
				button_3:rebuild():color(wb3):commence()
			else
				title:rebuild():color(unfocused):commence()
				button_1:rebuild():color(unfocused_btn):commence()
				button_2:rebuild():color(unfocused_btn):commence()
				button_3:rebuild():color(unfocused_btn):commence()
			end
		end)

		-- focus the window when its bar is clicked
		deco:on("decoration.pointer_button", function(w, name, _, pressed)
			if pressed and w == window and name == deco.name then
				hl.dispatch(hl.dsp.focus({ window = w }))
			end
		end)
	end,
})

hl.window_rule({ match = { class = ".*" }, decorations = "titlebar" })