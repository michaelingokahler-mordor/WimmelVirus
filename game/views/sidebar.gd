extends "res://views/figures.gd"

signal speed_selected(value: float)
signal capacity_selected(seats: int)
signal restart


var state: Dictionary
var controls := {}
var limits := {}
var speed := 1.0

func _ready() -> void:
	limits = {
		1: action("Solo","1",Rect2(120,450,50,37)),
		CityDay.CAR_SEATS: action("Shared","Bis 3",Rect2(177,450,87,37)),
	}
	for limit in limits:
		var selector: Button = limits[limit]
		selector.toggle_mode = true
		selector.tooltip_text = "Gilt ab der nächsten Abfahrt. Besetzte Autos fahren gemeinsam weiter."
		selector.pressed.connect(capacity_selected.emit.bind(limit))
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
	for limit in limits:
		limits[limit].disabled = snapshot.minute == CityDay.END
		limits[limit].set_pressed_no_signal(limit == snapshot.car_limit)
	if not state.is_empty() and state.minute == snapshot.minute and state.car_limit == snapshot.car_limit and rate == speed:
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
	lettering("EINWOHNER",19,194,14,TEAL,800)
	lettering("2.500",148,196,23,INK,800,114,HORIZONTAL_ALIGNMENT_RIGHT)
	line(19,205,263,205,Color("d9cea9"))
	var labels := {"home":"Zu Hause","out":"Unterwegs","away":"Am Ziel"}
	var y := 228
	for key in labels:
		lettering(labels[key],19,y,18,INK,600)
		lettering(str(state.counts[key]),165,y,20,INK,800,97,HORIZONTAL_ALIGNMENT_RIGHT)
		y += 27
	box(Rect2(18,295,246,67),Color("fffefa"),12,Color("ded2ab"),2)
	person(7,Vector2(49,353),0.48)
	lettering("Gelbe Tasche",85,322,17,INK,800)
	var where := {"stop_market":"Am Markt","stop_office":"Am Bürohalt","bus":"Im Bus","walk":"Zu Fuß","office":"Im Büro","cafe":"Im Café"}
	lettering(where.get(state.focus,"Zu Hause"),85,346,17,TEAL)
	box(Rect2(18,374,34,27),SUN,8)
	lettering("1",18,395,19,INK,900,34,HORIZONTAL_ALIGNMENT_CENTER)
	lettering("Linie 1",63,394,17,INK,800)
	lettering("%d / 5 Plätze" % state.counts.bus,141,394,16,TEAL,700,121,HORIZONTAL_ALIGNMENT_RIGHT)
	lettering("1 Auto" if state.counts.cars == 1 else "%d Autos" % state.counts.cars,19,430,17,INK,800)
	var riders: int = state.counts.riders
	lettering("%d %s" % [riders,"Person" if riders == 1 else "Personen"],116,430,16,TEAL,700,146,HORIZONTAL_ALIGNMENT_RIGHT)
	lettering("Pro Auto",19,475,16,INK,700)
	box(Rect2(18,501,246,7),Color("e5d9b8"),4)
	if t > 0:
		box(Rect2(18,501,246.0*t/CityDay.END,7),TEAL,4)
