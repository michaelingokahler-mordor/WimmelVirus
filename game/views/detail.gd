extends "res://views/vehicle.gd"

signal return_requested

const DESIGN := Vector2(998,666)
const TITLES := {&"stop":"Haltestelle Marktplatz", &"office":"Büro", &"bus":"Linie 1"}
const Shelter := preload("res://views/shelter.gd")
@export var background: Texture2D
var place: StringName
var state: Dictionary
var back: Button
var waiting_line: Control

func _ready() -> void:
	back = action("Back","←  Zurück zur Stadt",Rect2(18,16,207,48),true)
	back.pressed.connect(return_requested.emit)

func render(snapshot: Dictionary, target: StringName) -> void:
	state = snapshot
	place = target
	if place == &"stop":
		if not waiting_line:
			var stop := Shelter.new()
			stop.position = Vector2(300,126)
			stop.scale = Vector2.ONE*2.0
			stop.mouse_filter = MOUSE_FILTER_IGNORE
			add_child(stop)
			waiting_line = preload("res://views/queue.gd").new()
			waiting_line.mouse_filter = MOUSE_FILTER_IGNORE
			add_child(waiting_line)
		waiting_line.state = state
		waiting_line.queue_redraw()
	queue_redraw()

func _draw() -> void:
	var frame := Rect2(Vector2.ZERO,DESIGN)
	if place == &"bus":
		# Slide the actual town behind the cutaway as the bus leaves the square.
		var left := clampf(state.bus_position.x - 389,16,738)
		draw_texture_rect_region(background,frame,Rect2(left,389,780,520))
	else:
		draw_texture_rect(background,frame,false)
	box(Rect2(0,0,998,80),Color("fff7def5"))
	line(0,80,998,80,INK,2)
	lettering(TITLES[place],236,50,27,INK,800,522,HORIZONTAL_ALIGNMENT_CENTER)
	var count: int = state.places.values().count(String(place))
	var noun := "Person" if count == 1 else "Personen"
	if place == &"bus":
		noun = "Fahrgast" if count == 1 else "Fahrgäste"
	lettering("%d %s" % [count,noun],772,49,21,TEAL,700,199,HORIZONTAL_ALIGNMENT_RIGHT)
	match place:
		&"bus":
			bus(state, Vector2(499,580),0.85,true)
		&"office":
			person(5,Vector2(315,464),1.69)
			person(6,Vector2(675,453),1.69)
			if state.places[7] == "office":
				person(7,Vector2(493,570),1.94)
