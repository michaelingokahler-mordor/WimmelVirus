extends Control
## Transitions run on display time. They never own or advance a trip.

const SCENES := {
	&"stop": preload("res://views/stop.tscn"),
	&"bus": preload("res://views/bus.tscn"),
	&"office": preload("res://views/office.tscn"),
}
const DURATION := 0.48
var active: StringName
var moving := false
var detail: Control
var progress := 0.0
var focus: Vector2
var transition: Tween
@onready var table = get_parent()
@onready var world: Node2D = $"../World"

func _ready() -> void:
	resized.connect(_fit)

func render(state: Dictionary) -> void:
	if detail:
		detail.render(state,active)

func open_detail(place: StringName) -> void:
	if moving or detail or not SCENES.has(place):
		return
	active = place
	detail = SCENES[place].instantiate()
	add_child(detail)
	detail.return_requested.connect(back_to_table)
	render(table.street.state)
	show()
	_fit()
	_transition(1.0)

func back_to_table() -> void:
	if moving or not detail:
		return
	world.show()
	table.upper_road.queue_redraw()
	table.street.queue_redraw()
	table.crowd.queue_redraw()
	_transition(0.0)

func reset_view() -> void:
	if not detail:
		return
	if transition and transition.is_valid():
		transition.kill()
	_apply(0.0)
	_show_table()

func _transition(end: float) -> void:
	moving = true
	detail.back.disabled = true
	focus = table.focus_point(active)
	transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_method(_apply,progress,end,DURATION)
	transition.tween_callback(_arrived)

func _arrived() -> void:
	if progress > 0.5:
		moving = false
		world.hide()
		detail.back.disabled = false
	else:
		_show_table()

func _show_table() -> void:
	moving = false
	active = &""
	world.show()
	hide()
	detail.queue_free()
	detail = null
	table.refresh_hover()

func _fit() -> void:
	if detail:
		detail.fit_to(size,detail.DESIGN)
		_apply(progress)

func _apply(weight: float) -> void:
	progress = weight
	var zoom := 1.0 + weight * 1.55
	var aim := (Vector2.ONE*0.5 - focus*2.55).clamp(Vector2.ONE*-1.55,Vector2.ZERO)
	world.scale = size / table.DESIGN * zoom
	world.position = aim * size * weight
	detail.modulate.a = smoothstep(0.28,0.96,weight)
