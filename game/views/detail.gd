extends "res://views/vehicle.gd"

signal return_requested

const DESIGN := Vector2(998,666)
const TITLES := {&"stop":"Haltestelle Marktplatz", &"office":"Büro", &"bus":"Linie 1"}
const Shelter := preload("res://views/shelter.gd")
@export var background: Texture2D
var place: StringName
var back: Button
var waiting_line: Control
var occupants := []

func _ready() -> void:
	back = action("Back","←  Zurück zur Stadt",Rect2(18,16,207,48),true)
	back.pressed.connect(return_requested.emit)

func render(snapshot: Dictionary, target: StringName) -> void:
	state = snapshot
	place = target
	if place == &"office":
		occupants = Activity.office(state)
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
		_bus_street()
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
	if place == &"office" and count > occupants.size():
		occupancy = "%d von %d im Bild" % [occupants.size(),count]
	lettering(occupancy,727,34,19,TEAL,700,244,HORIZONTAL_ALIGNMENT_RIGHT)
	var sick: int = state.local_sick[place]
	lettering("%d krank vor Ort" % sick,727,58,17,Color("ad2430") if sick else INK,700,244,HORIZONTAL_ALIGNMENT_RIGHT)
	match place:
		&"bus":
			bus(Vector2(499,580),0.85,true)
		&"office":
			_office()

func _bus_street() -> void:
	# Two stone piers frame the square on the hidden part of the loop.
	var left := fposmod(state.bus_position.x-389.0,Line1.LOOP)
	var scale_x := DESIGN.x/780.0
	var tint := Color.WHITE.lerp(Color("516ba2"),state.dark)
	for offset in [-Line1.LOOP,0.0,Line1.LOOP]:
		for part in [Rect2(68,389,1400,520),Rect2(548,389,440,520)]:
			var start := 68.0 if part.position.x == 68 else 1468.0
			var target := Rect2((start+offset-left)*scale_x,0,part.size.x*scale_x+1,DESIGN.y)
			if target.end.x >= 0 and target.position.x <= DESIGN.x:
				draw_texture_rect_region(background,target,part,tint)
	# Pass a continuous row of flower beds below the wheels.
	var tile := Line1.LOOP/4
	var distance := fposmod(left,tile)
	for j in 3:
		var verge := Rect2((tile*j-distance)*scale_x,455*DESIGN.y/520,tile*scale_x+1,65*DESIGN.y/520)
		draw_texture_rect_region(background,verge,Rect2(248,844,tile,65),tint)
	for offset in [0.0,Line1.LOOP]:
		for edge in [68,1468]:
			var x: float = (edge+offset-left)*scale_x
			if x < -50 or x > 1048:
				continue
			box(Rect2(x-23,0,46,502),Color("b87f5a")*tint,0,Color("50362c"),3)
			for y in range(18,500,31):
				line(x-21,y,x+21,y,Color("f1c697")*tint,4)
			box(Rect2(x-30,164,60,14),INK,3)
			box(Rect2(x-20,110,40,55),Color("ffe7a4"),6,INK,5)
			line(x,110,x,162,INK,4)
			poly([Vector2(x-28,111),Vector2(x,90),Vector2(x+28,111)],INK)
			box(Rect2(x-29,486,58,21),Color("c89c72")*tint,3,INK,2)

func _office() -> void:
	# Draw the furniture between people at the desks and the front aisle.
	for a in occupants:
		if a.pos.y < 530:
			actor(a,a.pose == &"typing" or a.get("seated",false))
	_desk(136,474,208)
	_desk(654,467,206)
	# Laptop, keyboard, notepad and a pencil cup.
	box(Rect2(210,467,68,6),Color("6d8798"),2,INK,1)
	box(Rect2(235,432,57,38),Color("3a526a"),4,INK,3)
	box(Rect2(238,435,51,4),Color("819eb3"),2)
	disc(263,452,4,PAPER)
	for i in 3:
		line(161+i*5,467,156+i*9,445,TEAL if i == 0 else SUN,4)
	box(Rect2(156,454,22,18),Color("33ab9e"),4,INK,2)
	box(Rect2(711,451,68,16),PAPER,2,Color("b7854d"),2)
	for i in 5:
		line(720+11*i,462,720+11*i,460-(i*7)%10,TEAL if i<3 else SUN,7)
	box(Rect2(789,451,16,14),PAPER,3,INK,2)
	line(791,455,803,455,TEAL,3)
	for a in occupants:
		if a.pos.y >= 530:
			actor(a)

func _desk(x: int, y: int, w: int) -> void:
	box(Rect2(x+3,y+50,w-1,12),Color("572c2144"),6)
	for column in [x+9,x+w-24]:
		box(Rect2(column,y,15,56),Color("995a33"),3,Color("613d30"),2)
		line(column+4,y,column+4,y+50,Color("d48841"),3)
	box(Rect2(x+12,y+5,w-24,22),Color("bd6b34"),3,Color("734125"),2)
	box(Rect2(x,y-8,w,20),Color("eea654"),4,Color("773c21"),2)
	line(x+4,y-4,x+w-5,y-4,Color("ffe099"),5)
