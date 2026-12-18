extends Control

const DESIGN := Vector2(1536, 1024)
const Shelter := preload("res://views/shelter.gd")

func _ready() -> void:
	for point in [Vector2(304,622), Vector2(998,618)]:
		var stop := Shelter.new()
		stop.position = point
		stop.mouse_filter = MOUSE_FILTER_IGNORE
		$World.add_child(stop)
	resized.connect(_fit)
	_fit()

func _fit() -> void:
	$World.scale = size / DESIGN
