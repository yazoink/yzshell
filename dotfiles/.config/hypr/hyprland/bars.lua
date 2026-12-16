local ht = require("hyprtoolkit")

local wb1 = ht.color(window_button1)
local wb2 = ht.color(window_button2)
local wb3 = ht.color(window_button3)
local unfocused = ht.color(surface4)

local palette = ht.Palette.empty()
palette:set_color("background", ht.color(background))
palette:set_color("text", ht.color(foreground))

local BAR_HEIGHT = 40

local function fill()
	return ht.dynamic_size(ht.HT_SIZE_PERCENT, ht.HT_SIZE_PERCENT, 1, 1)
end

local function button(color, on_click)
    local btn = ht.RectangleBuilder.begin()
        :color(color)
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
        :color(palette:background())
        :size(ht.dynamic_size(ht.HT_SIZE_ABSOLUTE, ht.HT_SIZE_ABSOLUTE, 6, 1))
        :rounding(100)
        :commence() 
end

hl.decoration.register("titlebar", {
	edge = "top",
	size = BAR_HEIGHT,
	priority = 10001,
    --layer = "over",

	create = function(deco)
		local window = deco.window

		local bkgrnd = ht.RectangleBuilder.begin()
			:rounding({ 
				top_left = 19, -- set to 19 instead of 16 bc rounding_power doesn't apply
				top_right = 19, 
				bottom_left = 0, 
				bottom_right = 0 
			})
			:size(fill())
			:color(palette:background())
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

		local title = ht.TextBuilder.begin()
            :text(window.title)
            :color(unfocused)
            :font_size(ht.font_size(ht.HT_FONT_ABSOLUTE, 11))
            --:font_family("sans")
            :font_family("sans Bold")
            :size(ht.dynamic_size(ht.HT_SIZE_PERCENT, ht.HT_SIZE_PERCENT, 0.3, 1))
            :commence()
		title:set_position_flag(ht.HT_POSITION_FLAG_VCENTER, true)
		drag_area:add_child(title)

		row:add_child(filler())
		row:add_child(drag_area)
		row:add_child(button(wb3, function()
			hl.dispatch(hl.dsp.window.fullscreen({ 
                mode = "maximized", 
                action = "toggle", 
                window = window 
            }))
		end))
        row:add_child(button(wb2, function()
			hl.dispatch(hl.dsp.window.float({ 
                action = "toggle", 
                window = window 
            }))
		end))
		row:add_child(button(wb1, function()
			hl.dispatch(hl.dsp.window.close({ window = window }))
		end))
		row:add_child(filler())

		bkgrnd:add_child(row)
		deco.root:add_child(bkgrnd)

		-- keep the title up to date
		deco:on("window.title", function(w)
			if w == window then
				title:set_text(w.title)
			end
		end)
        deco:on("window.active", function(w, _)
            title:rebuild()
                :color(window == w and palette:text() or unfocused)
                :commence()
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
