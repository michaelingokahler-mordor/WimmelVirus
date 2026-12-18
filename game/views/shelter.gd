extends "res://views/paint.gd"
## Local origin is the upper left corner of the glass shelter.

func _draw() -> void:
	var steel := Color("174d56")
	var light := Color("51b5a7")
	poly([Vector2(-16,116), Vector2(188,119), Vector2(227,149), Vector2(18,149)], Color("48211646"))
	box(Rect2(7,25,176,97), Color("9cdad9cb"), 4, steel, 4)
	for x in [9, 65, 123, 177]:
		box(Rect2(x,30,6,96), steel)
		line(x+2,33,x+2,120,light)
	for x in [19,74,130]:
		line(x,76,x+25,41,Color("ffffff89"), 4)
		line(x,87,x+25,52,Color("ffffff66"), 2)
	# Timetable behind glass.
	box(Rect2(133,46,36,49), PAPER, 2, steel, 2)
	box(Rect2(135,48,32,8), Color("d7533e"))
	for y in range(60,92,6):
		line(139,y,163,y,Color("658182"),1.5)
	for x in [29,107]:
		box(Rect2(x,107,6,24), INK)
	for y in [91,100,111]:
		box(Rect2(19,y,104,8), Color("d28439"), 2, Color("89441e"), 1)
		line(21,y+1,121,y+1,Color("ffd074"),1.5)
	for x in [-1,185]:
		box(Rect2(x,18,8,117), steel, 2)
		line(x+2,24,x+2,133,light)
		box(Rect2(x-3,131,14,5), INK, 2)
	poly([Vector2(-10,22),Vector2(7,0),Vector2(185,0),Vector2(201,22)], steel)
	for i in 6:
		var x := 8 + 29*i
		poly([Vector2(x-13+2*i,19),Vector2(x,3),Vector2(x+26,3),Vector2(x+17+2*i,19)], light)
	box(Rect2(-10,19,211,12), steel, 4)
	line(-6,21,197,21,Color("b1f4d8"),2)
	box(Rect2(-38,6,7,132), steel, 3)
	line(-36,20,-36,134,light)
	box(Rect2(-48,133,26,6), INK, 3)
	disc(-35,7,26,INK)
	disc(-35,7,24,Color("ffdc43"))
	disc(-35,7,21,Color("087747"))
	disc(-35,7,18,Color("ffe451"))
	lettering("H",-53,17,28,Color("087747"),900,36,HORIZONTAL_ALIGNMENT_CENTER)
	box(Rect2(-54,36,39,23), PAPER, 3, steel, 2)
	lettering("1",-54,54,18,INK,800,39,HORIZONTAL_ALIGNMENT_CENTER)
