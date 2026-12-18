extends "res://views/figures.gd"
## Tiny walkers use a simpler silhouette than the cutaway models.

var state: Dictionary

func _draw() -> void:
	if state.is_empty():
		return
	for figure in state.figures:
		var id: int = figure.id
		var pos: Vector2 = figure.pos
		var step := sin(state.now*4.6+id) if figure.walking else 0.0
		if id == 7:
			person(id,pos,0.34,0.6*step)
		else:
			_small_person(pos,step,figure.child,id)

func _small_person(feet: Vector2, step: float, child: bool, id: int) -> void:
	var unit := (0.85 if child else 1.0) * (0.87 + feet.y/3150.0)
	var shadow := Color("47271950")
	var ink := Color("0d285b")
	var coat := [Color("2674f1"), Color("144fd6"), Color("2160df")][id%3] as Color
	draw_set_transform(feet,0.0,Vector2.ONE*unit)
	draw_line(Vector2(-4,1),Vector2(8,1),shadow,3.8,true)
	var legs := 3.4+step*1.6
	var head := Vector2(0,-21.0-absf(step)*0.7)
	var limbs := PackedVector2Array([Vector2(0,-18), Vector2(0,-9),
		Vector2(0,-16),Vector2(-5+step*2.7,-10),Vector2(0,-16),Vector2(5-step*2.7,-10),
		Vector2(0,-10),Vector2(-legs,0),Vector2(0,-10),Vector2(legs,0)])
	draw_multiline(limbs,ink,4.0)
	draw_multiline(limbs,coat,2.4)
	draw_circle(head,5,ink,true,-1,true)
	draw_circle(head,3.7,coat,true,-1,true)
	draw_circle(head-Vector2(1,1.3),1.35,Color("9dd5ff"),true,-1,true)
	if child:
		draw_line(Vector2(-4,-16),Vector2(-4,-10),Color("ef8842"),3.5)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
