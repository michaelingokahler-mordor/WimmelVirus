extends Control

const Trip := preload("res://city/trip.gd")
var trip := Trip.new()
var speed := 1.0

func _ready() -> void:
	resized.connect(_fit)
	$Sidebar/PanelArt.speed_selected.connect(_speed_selected)
	$Sidebar/PanelArt.restart.connect(_restart)
	_fit()
	_render()

func _process(delta: float) -> void:
	advance_time(delta)

func advance_time(delta: float) -> void:
	if speed > 0 and trip.elapsed < Trip.END:
		trip.advance(delta * speed)
		_render()

func _restart() -> void:
	trip.reset()
	$Table/Navigation.reset_view()
	_speed_selected(1.0)

func _speed_selected(value: float) -> void:
	speed = value
	_render()

func _render() -> void:
	var state := trip.snapshot()
	$Table.render(state)
	$Sidebar/PanelArt.render(state,speed)
	$Ticker/Strip.render(state)

func _fit() -> void:
	$Sidebar/PanelArt.fit_to($Sidebar.size, Vector2(282,666))
	$Ticker/Strip.fit_to($Ticker.size, Vector2(1280,54))
