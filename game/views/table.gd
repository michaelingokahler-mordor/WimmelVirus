extends Control

const DESIGN := Vector2(1536, 1024)
const Shelter := preload("res://views/shelter.gd")
var street := preload("res://views/street.gd").new()
var upper_road := preload("res://views/upper_road.gd").new()
var light := preload("res://views/lighting.gd").new()
var crowd := preload("res://views/crowd.gd").new()
var hovered: StringName
var inside := false

func _ready() -> void:
	upper_road.name = "UpperRoad"
	upper_road.mouse_filter = MOUSE_FILTER_IGNORE
	$World.add_child(upper_road)
	$World.add_child(light)
	crowd.mouse_filter = MOUSE_FILTER_IGNORE
	$World.add_child(crowd)
	for point in [Vector2(320,642), Vector2(965,642)]:
		var stop := Shelter.new()
		stop.scale = Vector2.ONE * 0.72
		stop.position = point
		stop.mouse_filter = MOUSE_FILTER_IGNORE
		$World.add_child(stop)
	var road := Control.new()
	road.position.x = Line1.LEFT
	road.size = Vector2(Line1.RIGHT-Line1.LEFT,DESIGN.y)
	road.clip_contents = true
	road.mouse_filter = MOUSE_FILTER_IGNORE
	$World.add_child(road)
	street.position.x = -Line1.LEFT
	street.mouse_filter = MOUSE_FILTER_IGNORE
	road.add_child(street)
	resized.connect(_fit)
	mouse_entered.connect(refresh_hover)
	mouse_exited.connect(_leave)
	_fit()

func render(state: Dictionary) -> void:
	upper_road.state = state
	street.state = state
	crowd.state = state
	light.render(state)
	var dusk := Color.WHITE.lerp(Color("97b7e5"),state.dark)
	street.self_modulate = dusk
	for item in $World.get_children():
		if item != light and item != $World/Town and item != upper_road:
			item.self_modulate = dusk
	upper_road.self_modulate = $World/Town.self_modulate.lerp(dusk,0.28)
	if $Navigation.visible:
		$Navigation.render(state)
	if not $Navigation.visible or $Navigation.moving:
		upper_road.queue_redraw()
		street.queue_redraw()
		crowd.queue_redraw()
		if inside:
			_hover(get_local_mouse_position())

func _fit() -> void:
	$World.scale = size / DESIGN

func _bounds(place: StringName) -> Rect2:
	match place:
		&"stop": return Rect2(272,626,202,109)
		&"office": return Rect2(1122,450,226,204)
		&"bus": return Rect2(street.state.bus_position - Vector2(146,109), Vector2(292,113))
	return Rect2()

func target_at(point: Vector2) -> StringName:
	if $Navigation.visible or street.state.is_empty():
		return &""
	var local := point * DESIGN / size
	if local.x < Line1.LEFT or local.x >= Line1.RIGHT:
		return &""
	for place in [&"bus",&"stop",&"office"]:
		if _bounds(place).has_point(local):
			return place
	return &""

func focus_point(place: StringName) -> Vector2:
	return _bounds(place).get_center() / DESIGN

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_hover(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var target := target_at(event.position)
		if target != &"":
			_leave()
			$Navigation.open_detail(target)

func _leave() -> void:
	inside = false
	_hover(Vector2(-1,-1))

func refresh_hover() -> void:
	var pointer := get_local_mouse_position()
	inside = Rect2(Vector2.ZERO,size).has_point(pointer)
	_hover(pointer)

func _hover(point: Vector2) -> void:
	var place := target_at(point)
	if hovered == place:
		return
	hovered = place
	mouse_default_cursor_shape = CURSOR_ARROW if place == &"" else CURSOR_POINTING_HAND
	street.highlight = place
	street.frame = _bounds(place)
	street.queue_redraw()
