extends "res://views/figures.gd"
## The same side elevation is used in the street and on the cutaway model.

func bus(state: Dictionary, origin: Vector2, factor: float, cutaway := false, at_stop := false) -> void:
	var zoom := Vector2(-factor,factor)
	draw_set_transform(origin,0,zoom)
	box(Rect2(-531,-37,1086,51),Color("120e115d"),25)
	box(Rect2(-415,-407,450,54),Color("eff0dc"),14,INK,7)
	for x in range(-380,-10,28):
		line(x,-393,x+6,-380,Color("648393"),10)
	box(Rect2(-540,-388,1080,330),SUN,47,INK,9)
	box(Rect2(-518,-375,1028,19),Color("fff1a2"),8)
	box(Rect2(-530,-330,1058,204),INK,18)
	box(Rect2(-512,-315,736,176),Color("9dd7de"),9)
	box(Rect2(-512,-237,736,98),Color("4e8d9f"))
	for i in state.seats.size():
		var x := Line1.seat_x(i)
		if cutaway:
			line(x-64,-315,x-64,-259,Color("936217"),6)
			draw_arc(Vector2(x-64,-256),11,0,TAU,24,SUN,6,true)
		else:
			line(x-64,-315,x-64,-140,INK,9)
			line(x-40,-303,x-58,-284,Color("ffffffae"),9)
		box(Rect2(x-54,-249,108,124),Color("054256"),16)
		box(Rect2(x-46,-237,92,96),Color("49b1a3"),10)
	for i in state.seats.size():
		var id: int = state.seats[i]
		if not id or (at_stop and state.boarded.has(id) and state.now-state.minute < 0.8):
			continue
		if cutaway:
			var rider := Activity.passenger(state,i)
			rider.pos = origin+zoom*rider.pos
			rider.size *= factor
			actor(rider,rider.pose != &"walk")
		else:
			person(id,origin+zoom*Vector2(Line1.seat_x(i),-127),factor*1.95,0,true)
		draw_set_transform(origin,0,zoom)
	box(Rect2(-532,-147,1063,73),SUN,20)
	box(Rect2(-529,-143,1058,12),Color("ffea89"),5)
	box(Rect2(-527,-105,1052,27),Color("e98711"),7)
	box(Rect2(-548,-82,1096,28),INK,10)
	box(Rect2(386,-312,138,169),Color("6bb6c7"),8)
	line(405,-249,448,-295,Color("a7e8eb"),12)
	line(432,-249,475,-295,Color("a7e8eb"),5)
	# Driver's cab, destination board and lamps.
	disc(433,-199,28,INK)
	line(429,-180,423,-139,INK,31)
	line(431,-162,478,-164,INK,14)
	line(473,-175,491,-149,INK,8)
	box(Rect2(400,-349,104,75),INK,12)
	box(Rect2(481,-130,55,34),PAPER,8,INK,5)
	box(Rect2(-537,-144,35,51),RED,9,INK,5)
	# Sliding door panels reveal the steps at a halt.
	box(Rect2(236,-332,143,272),INK,9)
	for y in [-125,-105,-85]:
		line(248,y,367,y,Color("b4b8ac"),9)
	var t: float = state.now-state.minute
	if at_stop and t >= 0.45 and t < 0.8 and not state.boarded.is_empty():
		var climb := smoothstep(0.45,0.8,t)
		var feet := origin+zoom*Vector2(307,-85-46*climb)
		person(state.boarded[0],feet,1.55*factor,sin(climb*TAU))
		draw_set_transform(origin,0,zoom)
	var panel: float = 59.0 - state.door * 53.0
	for x in [245.0,370.0-panel]:
		box(Rect2(x,-315,panel,235),Color("448596"),4)
		box(Rect2(x,-306,panel,130),Color("9ad4db"),4)
	for x in [-358,157]:
		disc(x,-73,76,INK)
		disc(x,-73,58,Color("374955"))
		disc(x,-73,40,Color("ccdee4"))
		disc(x,-73,27,Color("79909c"))
		for i in 5:
			var p := Vector2(x,-73) + Vector2.from_angle(i*TAU/5 - state.bus_position.x/20.0)*17
			disc(p.x,p.y,5,INK)
	disc(-118,-86,46,INK)
	# Draw the numbers in screen space so that the glyphs face the viewer.
	draw_set_transform(origin,0,Vector2.ONE*factor)
	lettering("1",-504,-285,65,SUN,900,104,HORIZONTAL_ALIGNMENT_CENTER)
	lettering("1",72,-61,72,SUN,900,92,HORIZONTAL_ALIGNMENT_CENTER)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
