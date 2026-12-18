extends "res://views/figures.gd"

signal speed_selected(value: float)
signal restart

const Trip := preload("res://city/trip.gd")
var state: Dictionary
var controls := {}
var speed := 1.0

func _ready() -> void:
	controls = {
		0.0: action("Pause","Pause",Rect2(18,534,88,44)),
		1.0: action("Normal","1×",Rect2(113,534,72,44)),
		2.0: action("Double","2×",Rect2(192,534,72,44)),
	}
	for value in controls:
		var button: Button = controls[value]
		button.toggle_mode = true
		button.pressed.connect(speed_selected.emit.bind(value))
	action("Reset","Neu starten",Rect2(18,591,246,48),true).pressed.connect(restart.emit)

func render(snapshot: Dictionary, rate: float) -> void:
	state = snapshot
	speed = rate
	for value in controls:
		var complete: bool = state.elapsed >= Trip.END
		controls[value].disabled = complete
		controls[value].set_pressed_no_signal(not complete and value == speed)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,282,666), PAPER)
	line(1,0,1,666,Color("726342"),2)
	draw_string_outline(face(900),Vector2(17,52),"Wimmelvirus",HORIZONTAL_ALIGNMENT_LEFT,250,36,6,Color.WHITE)
	lettering("Wimmelvirus",17,52,36,INK,900)
	disc(59,25,5,TEAL)
	line(18,72,264,72,Color("d9cea9"))
	if state.is_empty():
		return
	box(Rect2(18,91,46,36), SUN, 10)
	lettering("1",18,117,24,INK,900,46,HORIZONTAL_ALIGNMENT_CENTER)
	lettering("Linie 1",76,118,25,INK,800)
	lettering("Marktplatz → Büro",18,155,19,INK,600)
	box(Rect2(18,177,246,102),Color("fffefa"),14,Color("ded2ab"),2)
	person(7,Vector2(54,263),0.66)
	lettering("Gelbe Tasche",96,216,20,INK,800)
	var where := {"stop":"Wartet","bus":"Im Bus","walk":"Zu Fuß","office":"Im Büro"}
	lettering(where[state.places[7]],96,248,20,TEAL)
	lettering("PERSONEN",19,315,14,TEAL,800)
	var labels := {"stop":"Am Marktplatz","bus":"Im Bus","office":"Im Büro"}
	var y := 349
	for place in labels:
		lettering(labels[place],19,y,18,INK,600)
		lettering(str(state.places.values().count(place)),216,y,20,INK,800,46,HORIZONTAL_ALIGNMENT_RIGHT)
		y += 34
	line(18,438,264,438,Color("d9cea9"))
	var complete: bool = state.elapsed >= Trip.END
	var status := "Angekommen" if complete else ("Pause" if speed == 0 else "Fahrzeit")
	lettering(status,18,476,18,TEAL,700)
	lettering("0:%02d" % int(state.elapsed),182,478,26,INK,800,80,HORIZONTAL_ALIGNMENT_RIGHT)
	box(Rect2(18,496,246,8),Color("e5d9b8"),4)
	box(Rect2(18,496,246*state.elapsed/Trip.END,8),TEAL,4)
