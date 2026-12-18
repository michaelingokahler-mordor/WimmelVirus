extends Node2D
## Add light only to the miniature. The interface keeps its paper colours.

const WINDOWS := [
	[157,163],[192,167],[229,143],[270,121],[301,124],[416,99],[441,120],[497,201],
	[674,135],[706,134],[824,135],[859,170],[987,111],[1013,208],[1057,124],[1105,203],
	[1281,151],[1347,165],[1378,154],[1405,148],[1330,192],[133,419],[187,413],[221,357],
	[255,350],[390,383],[440,356],[494,365],[512,360],[1035,347],[1083,322],[1131,362],
	[1277,350],[1364,367],[1392,418],[1426,418],[154,645],[191,631],[285,542],[367,546],
	[329,611],[390,608],[1154,515],[1244,515],[1314,566],[1230,630]
]
const LAMPS := [[221,261],[560,252],[787,233],[968,261],[1330,246],[379,338],[572,467],[965,470],[350,641],[768,582],[1240,653],[282,716],[936,717],[574,711],[1420,704]]

var glow := GradientTexture2D.new()
var minute := -1

func _ready() -> void:
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = blend
	glow.gradient = Gradient.new()
	glow.gradient.colors = PackedColorArray([Color.WHITE,Color("ffffffe0"),Color("ffffff35"),Color.TRANSPARENT])
	glow.gradient.offsets = PackedFloat32Array([0.0,0.12,0.6,1.0])
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5,0.5)
	glow.fill_to = Vector2(0.5,1.0)
	glow.width = 128
	glow.height = 128

func render(frame: Dictionary) -> void:
	var night: float = frame.dark
	var twilight := maxf(1.0-smoothstep(0,84,frame.now),1.0-smoothstep(0,90,absf(frame.now-826)))
	var tone := Color.WHITE.lerp(Color("ffbd91"),twilight*0.68).lerp(Color("384e88"),night)
	$"../Town".self_modulate = tone
	self_modulate.a = clampf(night + twilight*0.35,0,1)
	if minute != frame.minute:
		minute = frame.minute
		queue_redraw()

func _draw() -> void:
	for point in LAMPS:
		var pos := Vector2(point[0],point[1])
		draw_texture_rect(glow,Rect2(pos-Vector2(90,64),Vector2(180,128)),false,Color("ff993863"))
	for i in WINDOWS.size():
		if i%4 != 0 and minute > 895 + (i*37)%233 and minute < 1320 + (i*83)%116:
			continue
		var cell: Array = WINDOWS[i]
		var pos := Vector2(cell[0],cell[1])
		draw_texture_rect(glow,Rect2(pos-Vector2(26,35),Vector2(52,70)),false,Color("ff862577"))
		for dx in [-6,1]:
			draw_rect(Rect2(pos+Vector2(dx,-7),Vector2(5,14)),Color("ffbc58bf"))
