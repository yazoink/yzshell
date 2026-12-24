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
	return ht.RectangleBuilder
		.begin()
		:color(bg)
		:size(ht.dynamic_size(ht.HT_SIZE_ABSOLUTE, ht.HT_SIZE_ABSOLUTE, 6, 1))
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

		local row = ht.RowLayoutBuilder.begin():gap(8):size(fill()):commence()

		-- everything left of the buttons: shows the title, drags the window
		local drag_area = ht.NullBuilder.begin():commence()
		drag_area:set_grow(true)
		drag_area:set_receives_mouse(true)
		drag_area:set_mouse_button(function(mouse_button, pressed)
			if pressed and mouse_button == ht.MOUSE_BUTTON_LEFT then
				deco:drag()
			end
		end)

		local title = ht
			.TextBuilder
			.begin()
			:text(window.title)
			--:color(unfocused)
			:font_size(ht.font_size(ht.HT_FONT_ABSOLUTE, 11))
			--:font_family("sans")
			:font_family("sans Bold")
			:color(window.active and fg or unfocused)
			:size(ht.dynamic_size(ht.HT_SIZE_PERCENT, ht.HT_SIZE_PERCENT, 0.3, 1))
			:commence()
		title:set_position_flag(ht.HT_POSITION_FLAG_VCENTER, true)
		drag_area:add_child(title)

		local button_1 = button(window.active and wb3 or unfocused_btn, function()
			hl.dispatch(hl.dsp.window.float({
				action = "toggle",
				window = window,
			}))
		end)
		local button_2 = button(window.active and wb2 or unfocused_btn, function()
			hl.dispatch(hl.dsp.window.fullscreen({
				mode = "maximized",
				action = "toggle",
				window = window,
			}))
		end)
		local button_3 = button(window.active and wb1 or unfocused_btn, function()
			hl.dispatch(hl.dsp.window.close({ window = window }))
		end)

		row:add_child(filler())
		row:add_child(drag_area)
		row:add_child(button_1)
		row:add_child(button_2)
		row:add_child(button_3)
		row:add_child(filler())

		bar:add_child(row)
		deco.root:add_child(bar)

		-- keep the title up to date
		deco:on("window.title", function(w)
			if w == window then
				title:set_text(w.title)
			end
		end)

		-- change title and button colours on focus
		deco:on("window.active", function(w, _)timeout = 3000
			if window == w then
				title:rebuild():color(fg):commence()
				button_1:rebuild():color(wb3):commence()
				button_2:rebuild():color(wb2):commence()
				button_3:rebuild():color(wb1):commence()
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