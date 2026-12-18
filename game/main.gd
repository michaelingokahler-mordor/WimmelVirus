extends Control

const SEED := 42
var initial_health := {6:&"I"}
var day := CityDay.new()
var projection := CityFrame.new()
var fraction := 0.0
var speed := 1.0

func _ready() -> void:
	day.reset(SEED,{},initial_health)
	resized.connect(_fit)
	$Sidebar/PanelArt.speed_selected.connect(_speed_selected)
	$Sidebar/PanelArt.restart.connect(_restart)
	$Sidebar/PanelArt.capacity_selected.connect(_capacity_selected)
	_fit()
	_render()

func _process(delta: float) -> void:
	advance_time(delta)

func advance_time(delta: float) -> void:
	if speed <= 0 or day.minute >= CityDay.END or delta <= 0:
		return
	fraction += delta * speed * 2.0
	var steps := floori(fraction+0.0000001)
	if steps > 0:
		# Place changes follow city minutes, even if a single frame spans several.
		for i in mini(steps,CityDay.END-day.minute):
			day.advance_minutes(1)
			projection.sync_minute(day)
		fraction = 0.0 if day.minute == CityDay.END else maxf(0,fraction-steps)
	_render()

func _restart() -> void:
	day.reset(SEED,{},initial_health)
	projection = CityFrame.new()
	fraction = 0.0
	$Table/Navigation.reset_view()
	_speed_selected(1.0)

func _capacity_selected(seats: int) -> void:
	day.set_car_limit(seats)
	_render()

func _speed_selected(value: float) -> void:
	speed = value
	_render()

func _render() -> void:
	var state := projection.build(day,fraction)
	$Table.render(state)
	$Sidebar/PanelArt.render(state,speed)
	$Ticker/Strip.render(state)

func _fit() -> void:
	$Sidebar/PanelArt.fit_to($Sidebar.size, Vector2(282,666))
	$Ticker/Strip.fit_to($Ticker.size, Vector2(1280,54))
