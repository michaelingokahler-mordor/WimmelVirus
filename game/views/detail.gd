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
		# Loop the street behind the seats without a camera jump at the edge.
		var left := fposmod(state.bus_position.x-389.0,Line1.LOOP)
		draw_rect(frame,INK)
		for offset in [0.0,Line1.LOOP]:
			var source := Rect2(68,389,1400,520)
			var target := Rect2((68+offset-left)*DESIGN.x/780.0,0,1400*DESIGN.x/780.0,DESIGN.y)
			draw_texture_rect_region(background,target,source,Color.WHITE.lerp(Color("516ba2"),state.dark))
	else:
		draw_texture_rect(background,frame,false,Color.WHITE.lerp(Color("516ba2"),state.dark))
	box(Rect2(0,0,998,80),Color("fff7def5"))
	line(0,80,998,80,INK,2)
	lettering(TITLES[place],236,50,27,INK,800,522,HORIZONTAL_ALIGNMENT_CENTER)
	var count: int = state.counts[place]
	var noun := "Person" if count == 1 else "Personen"
	if place == &"bus":
		noun = "Fahrgast" if count == 1 else "Fahrgäste"
	var occupancy := "%d %s" % [count,noun]
	if place == &"office" and count > state.office.size():
		occupancy = "%d von %d im Bild" % [state.office.size(),count]
	lettering(occupancy,727,49,20,TEAL,700,244,HORIZONTAL_ALIGNMENT_RIGHT)
	match place:
		&"bus":
			bus(state, Vector2(499,580),0.85,true)
		&"office":
			var slots := [Vector2(197,438),Vector2(324,451),Vector2(664,451),Vector2(775,438),
				Vector2(527,461),Vector2(121,535),Vector2(881,535),Vector2(250,567),
				Vector2(744,567),Vector2(378,559),Vector2(621,559),Vector2(500,582)]
			for i in state.office.size():
				if state.office[i]:
					person(state.office[i],slots[i],1.22 if i < 5 else 1.36)
