extends "res://views/figures.gd"

signal speed_selected(value: float)
signal restart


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
	if not state.is_empty() and state.minute == snapshot.minute and rate == speed:
		for value in controls:
			controls[value].set_pressed_no_signal(value == speed)
		return
	state = snapshot
	speed = rate
	for value in controls:
		var complete: bool = state.minute == CityDay.END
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
	var t: int = state.minute
	var complete := t == CityDay.END
	box(Rect2(18,88,246,79),INK,13)
	if t >= 840 and t < 1420:
		disc(53,127,17,PAPER)
		disc(61,121,16,INK)
	else:
		for i in 8:
			var dir := Vector2.from_angle(PI*i/4)
			draw_line(Vector2(53,127)+dir*17,Vector2(53,127)+dir*22,SUN,3.0,true)
		disc(53,127,13,SUN)
	var label := "Tagesende" if complete else ("Pause" if speed == 0 else "Tag 1")
	lettering(label,92,114,15,Color("98ded1"))
	lettering(state.time,90,151,35,PAPER,800)
	lettering("EINWOHNER",19,207,14,TEAL,800)
	lettering("2.500",148,209,24,INK,800,114,HORIZONTAL_ALIGNMENT_RIGHT)
	line(19,223,263,223,Color("d9cea9"))
	var labels := {"home":"Zu Hause","out":"Unterwegs","away":"Am Ziel"}
	var y := 253
	for key in labels:
		lettering(labels[key],19,y,18,INK,600)
		lettering(str(state.counts[key]),165,y,20,INK,800,97,HORIZONTAL_ALIGNMENT_RIGHT)
		y += 33
	box(Rect2(18,341,246,89),Color("fffefa"),14,Color("ded2ab"),2)
	person(7,Vector2(51,412),0.54)
	lettering("Gelbe Tasche",90,373,18,INK,800)
	var where := {"stop_market":"Am Markt","stop_office":"Am Bürohalt","bus":"Im Bus","walk":"Zu Fuß","office":"Im Büro","cafe":"Im Café"}
	lettering(where.get(state.focus,"Zu Hause"),90,403,18,TEAL)
	box(Rect2(18,450,34,30),SUN,9)
	lettering("1",18,472,20,INK,900,34,HORIZONTAL_ALIGNMENT_CENTER)
	lettering("Linie 1",63,472,18,INK,800)
	lettering("%d / 5 Plätze" % state.counts.bus,141,472,16,TEAL,700,121,HORIZONTAL_ALIGNMENT_RIGHT)
	box(Rect2(18,501,246,7),Color("e5d9b8"),4)
	if t > 0:
		box(Rect2(18,501,246.0*t/CityDay.END,7),TEAL,4)
