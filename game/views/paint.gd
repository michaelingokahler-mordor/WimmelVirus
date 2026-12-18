extends Control
## Artwork is authored in local coordinates; UI and scenery scale independently.

const INK := Color("16283b")
const PAPER := Color("fff7de")
const TEAL := Color("10695f")
const SUN := Color("ffbf30")
const BLUE := Color("174fe4")
const RED := Color("df393b")

static var _fonts: Dictionary = {}

static func face(weight := 700) -> SystemFont:
	if not _fonts.has(weight):
		var font := SystemFont.new()
		font.font_names = PackedStringArray(["Segoe UI", "Trebuchet MS", "Noto Sans"])
		font.font_weight = weight
		_fonts[weight] = font
	return _fonts[weight]

func lettering(s: String, x: float, y: float, px: int, color := INK, weight := 700, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(face(weight), Vector2(x, y), s, align, width, px, color)

func box(rect: Rect2, fill: Color, radius := 0, border := Color.TRANSPARENT, stroke := 0) -> void:
	if radius == 0 and stroke == 0:
		draw_rect(rect, fill)
		return
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	style.border_color = border
	style.set_border_width_all(stroke)
	style.corner_detail = 8
	draw_style_box(style, rect)

func line(x: float, y: float, x2: float, y2: float, color: Color, width := 2.0) -> void:
	draw_line(Vector2(x,y), Vector2(x2,y2), color, width, true)

func disc(x: float, y: float, radius: float, color: Color) -> void:
	draw_circle(Vector2(x, y), radius, color, true, -1.0, true)

func poly(points: PackedVector2Array, color: Color) -> void:
	draw_colored_polygon(points, color)

func fit_to(frame: Vector2, design: Vector2) -> void:
	scale = frame / design
	size = design

func action(key: String, caption: String, rect: Rect2, filled := false) -> Button:
	var button := Button.new()
	button.name = key
	button.text = caption
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.add_theme_font_override("font",face(700))
	button.add_theme_font_size_override("font_size",17)
	for mode in ["normal","hover","pressed","hover_pressed","focus","disabled"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(10)
		style.set_border_width_all(2)
		style.border_color = TEAL
		style.bg_color = PAPER
		var font_color := TEAL
		if mode == "focus":
			style.bg_color = Color.TRANSPARENT
			style.border_color = SUN
		elif mode == "disabled":
			font_color = Color("7a7667")
			style.border_color = Color("d8d0bb")
		elif mode == "hover" or mode == "hover_pressed":
			style.bg_color = Color("117765")
			font_color = Color.WHITE
		elif filled or mode == "pressed":
			style.bg_color = TEAL
			font_color = Color.WHITE
		button.add_theme_stylebox_override(mode,style)
		button.add_theme_color_override("font_" + ("" if mode == "normal" else mode+"_") + "color",font_color)
	button.position = rect.position
	button.size = rect.size
	add_child(button)
	button.owner = owner
	button.unique_name_in_owner = true
	return button
