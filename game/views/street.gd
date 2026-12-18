extends "res://views/vehicle.gd"

const BUS_SCALE := 0.265
var state: Dictionary
var highlight: StringName
var frame: Rect2

func _draw() -> void:
	if state.is_empty():
		return
	var t: float = state.elapsed
	for id in [5,6,7]:
		if state.places[id] == "office":
			person(id, {5: Vector2(1148,471),6: Vector2(1297,392),7: Vector2(1241,575)}[id],0.46)
	if state.places[7] == "walk":
		person(7,state.foot,0.64,0.62*sin(t*10))
	for id in state.queue:
		person(id,state.queue[id],0.65,queue_stride(state.queue[id].x))
	bus(state,state.bus_position,BUS_SCALE)
	if not highlight.is_empty():
		var bounds := frame
		if highlight == &"bus":
			bounds.position = state.bus_position - Vector2(146,109)
		box(bounds.grow(5),Color.TRANSPARENT,18,Color("16283baf"),9)
		box(bounds.grow(3),Color("fff2bf15"),16,Color("fffad6"),5)
