extends Control

const DESIGN := Vector2(1536, 1024)
const Shelter := preload("res://views/shelter.gd")
var street := preload("res://views/street.gd").new()

func _ready() -> void:
	for point in [Vector2(304,622), Vector2(998,618)]:
		var stop := Shelter.new()
		stop.position = point
		stop.mouse_filter = MOUSE_FILTER_IGNORE
		$World.add_child(stop)
	street.mouse_filter = MOUSE_FILTER_IGNORE
	$World.add_child(street)
	resized.connect(_fit)
	_fit()

func render(state: Dictionary) -> void:
	street.state = state
	street.queue_redraw()

func _fit() -> void:
	$World.scale = size / DESIGN
