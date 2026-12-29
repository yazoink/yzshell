hl.config({
	decoration = {
		rounding = rounding,
		--rounding_power = 4.0,
		dim_modal = false,
		dim_around = false,
		dim_inactive = false,
		--dim_strength = 0.05,
		--dim_special = 0.2,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		border_part_of_window = true,
		shadow = {
			enabled = true,
			range = 20,
			offset = { 0, 2 },
			render_power = 4,
			color = "rgba(00000020)",
		},
		blur = { enabled = false },
	},
})