extends "res://views/vehicle.gd"
## Front layer of the stop. Passengers leave the queue at the open door.

var state: Dictionary

func _draw() -> void:
	for id in state.queue:
		var x: float = 300 + 2.0 * (state.queue[id].x - 304)
		person(id,Vector2(x,394),1.86,queue_stride(state.queue[id].x))
	var center: float = 610 + 4.5 * (state.bus_position.x - 446)
	if center < 1300:
		bus(state,Vector2(center,600),0.48)
