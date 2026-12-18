extends "res://views/vehicle.gd"
## The first people in line are nearest to the entry door.

var state: Dictionary

func _draw() -> void:
	for commuter in Activity.queue(state):
		actor(commuter)
	var t: float = state.now-state.minute
	if state.service.stop == &"market" and t < 0.45:
		for i in state.boarded.size():
			var phase := smoothstep(0.0,0.45,t)
			var feet := Vector2(282+80*i,390).lerp(Vector2(287,504),phase)
			person(state.boarded[i],feet,lerpf(1.31,0.81,phase),sin(phase*TAU))
	var center: float = 435 + 4.5 * (state.bus_position.x - Line1.MARKET.x)
	if center > -300 and center < 1300:
		bus(state,Vector2(center,600),0.48,false,true)
