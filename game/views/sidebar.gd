extends "res://views/paint.gd"

func _draw() -> void:
	draw_rect(Rect2(0,0,282,666), PAPER)
	line(1,0,1,666,Color("726342"),2)
	draw_string_outline(face(900),Vector2(17,52),"Wimmelvirus",HORIZONTAL_ALIGNMENT_LEFT,250,36,6,Color.WHITE)
	lettering("Wimmelvirus",17,52,36,INK,900)
	disc(59,25,5,TEAL)
	line(18,72,264,72,Color("d9cea9"))
	box(Rect2(18,96,46,36), SUN, 10)
	lettering("1",18,122,24,INK,900,46,HORIZONTAL_ALIGNMENT_CENTER)
	lettering("Linie 1",76,123,24,INK,800)
	lettering("Marktplatz",23,184,19)
	lettering("Büro",23,223,19)
