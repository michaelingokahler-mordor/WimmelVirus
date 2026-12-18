extends "res://views/vehicle.gd"

const BUS_SCALE := 0.265
var state: Dictionary
var highlight: StringName
var frame: Rect2

func _draw() -> void:
	if state.is_empty():
		return
	for i in state.office.size():
		var feet := Vector2(1155+52*(i%4),524+54*floori(i/4.0))
		person(state.office[i],feet,0.27)
	for id in state.walkers:
		var pos: Vector2 = state.walkers[id]
		person(id,pos,0.36 if id == 7 else 0.245,0.55*sin(state.now*5 + id))
	for stop in state.queues:
		var waiting: Array = state.queues[stop]
		for i in mini(9,waiting.size()):
			var x := (476 if stop == &"market" else 1108) - 25*i
			person(waiting[i],Vector2(x,730),0.34)
	bus(state,state.bus_position,BUS_SCALE)
	if not highlight.is_empty():
		var bounds := frame
		if highlight == &"bus":
			bounds.position = state.bus_position - Vector2(146,109)
		box(bounds.grow(5),Color.TRANSPARENT,18,Color("16283baf"),9)
		box(bounds.grow(3),Color("fff2bf15"),16,Color("fffad6"),5)
