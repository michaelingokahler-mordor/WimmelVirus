extends "res://views/vehicle.gd"
## The first people in line are nearest to the entry door.

var state: Dictionary

func _draw() -> void:
	var waiting: Array = state.queues.market
	for i in mini(9,waiting.size()):
		var x := 282.0 + 80.0*i
		person(waiting[i],Vector2(x,390),1.37)
	var center: float = 435 + 4.5 * (state.bus_position.x - Line1.MARKET.x)
	if center > -300 and center < 1300:
		bus(state,Vector2(center,600),0.48)
