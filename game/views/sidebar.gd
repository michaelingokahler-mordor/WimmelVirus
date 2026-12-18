extends "res://views/figures.gd"

signal speed_selected(value: float)
signal capacity_selected(seats: int)
signal restart

const PLOT := Rect2(29,243,224,35)
const LABELS := ["Unauffällig","Krank","Genesen","Verstorben"]
const TONES := [BLUE,RED,GREEN,GREY]
const RIGHT := HORIZONTAL_ALIGNMENT_RIGHT
const CENTER := HORIZONTAL_ALIGNMENT_CENTER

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

func chart_points(series: PackedInt32Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	var peak := 4
	for count in series:
		peak = maxi(peak,count)
	var step := PLOT.size.x / maxi(1,series.size()-1)
	for i in series.size():
		points.append(Vector2(PLOT.position.x+i*step,PLOT.end.y-PLOT.size.y*series[i]/peak))
	return points

func _health() -> void:
	var h: Dictionary = state.health
	var counts := [h.quiet,h.sick,h.recovered,h.dead]
	lettering("STADT",19,107,14,TEAL,800)
	lettering("2.500 Einwohner",86,107,16,INK,700,177,RIGHT)
	line(19,113,263,113,Color("d9cea9"))
	for i in counts.size():
		var y := 133+22*i
		disc(26,y-6,5.5,TONES[i])
		lettering(LABELS[i],41,y,16,INK,600)
		lettering(str(counts[i]),194,y,18,INK,800,68,RIGHT)
	box(Rect2(18,209,246,79),Color("fffefa"),10,Color("e2d6af"),1)
	lettering("Krank in der Stadt",28,230,15,INK,700)
	lettering(str(h.sick),186,231,17,Color("bc252e"),800,68,RIGHT)
	for y in [PLOT.position.y,PLOT.get_center().y,PLOT.end.y]:
		line(PLOT.position.x,y,PLOT.end.x,y,Color("e6e1d3"),1)
	var points := chart_points(state.curve)
	if points.size() > 1:
		draw_polyline(points,RED,2.4,true)
	draw_circle(points[-1],4,RED,true,-1,true)

func _draw() -> void:
	draw_rect(Rect2(0,0,282,666),PAPER)
	line(1,0,1,666,Color("726342"),2)
	draw_string_outline(face(900),Vector2(18,35),"Wimmelvirus",HORIZONTAL_ALIGNMENT_LEFT,246,30,5,Color.WHITE)
	lettering("Wimmelvirus",18,35,30,INK,900)
	if state.is_empty():
		return
	var t: int = state.minute
	box(Rect2(18,46,246,40),INK,10)
	if t >= 840 and t < 1420:
		disc(40,66,11,PAPER)
		disc(45,62,10,INK)
	else:
		for i in 8:
			var dir := Vector2.from_angle(PI*i/4)
			draw_line(Vector2(40,66)+dir*10,Vector2(40,66)+dir*14,SUN,2.0,true)
		disc(40,66,7,SUN)
	var label := "Tagesende" if t == CityDay.END else ("Pause" if speed == 0 else "Tag 1")
	lettering(label,63,72,16,Color("98ded1"))
	lettering(state.time,156,75,25,PAPER,800,96,RIGHT)
	_health()
	var titles := ["Zu Hause","Unterwegs","Am Ziel"]
	var locations := [state.counts.home,state.counts.out,state.counts.away]
	for i in titles.size():
		var x := 15+i*84
		lettering(titles[i],x,307,14,TEAL,700,84,CENTER)
		lettering(str(locations[i]),x,327,18,INK,800,84,CENTER)
	box(Rect2(18,336,246,34),Color("fffefa"),8,Color("ded2ab"),1)
	if state.focus != &"inactive":
		person(7,Vector2(34,367),0.28)
	lettering("Gelbe Tasche",48,358,15,INK,700)
	var where := {"stop_market":"Am Markt","stop_office":"Am Bürohalt","bus":"Im Bus","walk":"Zu Fuß","office":"Im Büro","cafe":"Im Café","inactive":"Verstorben"}
	lettering(where.get(state.focus,"Zu Hause"),150,358,15,TEAL,700,106,RIGHT)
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
