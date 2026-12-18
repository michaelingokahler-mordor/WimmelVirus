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
