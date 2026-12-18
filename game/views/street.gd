extends "res://views/vehicle.gd"

const BUS_SCALE := 0.265
var state: Dictionary
var highlight: StringName
var frame: Rect2

func _draw() -> void:
	if state.is_empty():
		return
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
