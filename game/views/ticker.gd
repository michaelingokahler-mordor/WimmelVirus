extends "res://views/paint.gd"

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,54), INK)
	draw_rect(Rect2(0,0,174,54), Color("c93936"))
	disc(22,27,5,PAPER)
	lettering("STADTFUNK",38,34,19,Color.WHITE,900)
	lettering("Guten Morgen! Die Linie 1 fährt vom Marktplatz zum Büro.",194,34,19,PAPER,600)
