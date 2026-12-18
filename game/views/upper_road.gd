extends "res://views/figures.gd"
## Miniatures on the upper street, behind pedestrians on the near pavement.
const PAINT := ["ef6244","0bafac","ffd154","9a70cd","f2f4e3","69b94d","ec9051"]
const ASPHALT := Color("655866")
const STONE := Color("e3b585")
const ARCH := Color("55434a")
const CURB := Color("875448")

func _draw() -> void:
	if state.is_empty():
		return
	box(Rect2(90,239,1356,47),CURB)
	box(Rect2(90,240,1356,45),STONE)
	box(Rect2(90,243,1356,39),ASPHALT)
	line(100,245,1436,245,Color("493e4d"),3)
	line(100,281,1436,281,Color("ac8f83"),2)
	for x in range(160,1390,49):
		line(x,263,x+25,263,Color("fff3dc"),2)
	for x in [334,568,950,1174]:
		_underpass(x,235)
		_underpass(x,291)
	_garage(134,state.counts.west > 0)
	_garage(1402,state.counts.east > 0)
	for east in [false,true]:
		for car in state.cars:
			if car.eastbound == east:
				_auto(car)

func _underpass(x: int, y: int) -> void:
	box(Rect2(x-21,y-6,42,12),Color("705453"),2,Color("ffe7bf"),2)
	for i in 3:
		line(x-16,y-4+i*3,x+16,y-4+i*3,Color("cca98b").darkened(i*0.18),2)
	for sign_x in [x-21,x+21]:
		line(sign_x,y-12,sign_x,y+3,INK,2)
		disc(sign_x,y-11,2,SUN)

func _garage(x: float, busy: bool) -> void:
	draw_set_transform(Vector2(x,0),0,Vector2.ONE)
	# Recessed portal, stepped lintel and two concrete side walls.
	box(Rect2(-62,196,131,97),Color("44272871"),10)
	box(Rect2(-64,193,128,95),Color("eac6a0"),7,ARCH,3)
	box(Rect2(-53,218,106,65),Color("473b49"),5,ARCH,2)
	box(Rect2(-47,223,94,58),Color("192739"),3)
	poly([Vector2(-47,262),Vector2(47,262),Vector2(54,282),Vector2(-54,282)],ASPHALT)
	for dx in [-55,55]:
		box(Rect2(dx-5,215,10,69),Color("ffe6be"),2,CURB,1.5)
		for y in range(237,282,11):
			box(Rect2(dx-5,y,10,5),Color("533e40"))
		box(Rect2(dx-4,222,8,7),Color("49ed9e"),2,INK,1)
	box(Rect2(-69,186,138,10),Color("146964"),3,ARCH,2)
	line(-64,189,63,189,Color("64c7b2"),2)
	box(Rect2(-51,198,102,17),Color("2d4d66"),3)
	for dx in [-36,-20,20,36]:
		line(dx-4,204,dx,209,Color("ffc54a"),3)
		line(dx,209,dx+4,204,Color("ffc54a"),3)
	box(Rect2(-16,184,32,34),Color("1765b7"),6,Color("fff6d8"),2)
	lettering("P",-15,210,25,Color.WHITE,900,30,HORIZONTAL_ALIGNMENT_CENTER)
	for lamp in [-31,0,31]:
		box(Rect2(lamp-8,222,16,3),Color("ffefac"),1)
	for i in 8:
		box(Rect2(-48+i*12,282,8,3),Color("fff0ca"),1)
	if busy:
		disc(54,202,4,SUN)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func _auto(car: Dictionary) -> void:
	var driver: int = car.ids[0]
	var daylight := smoothstep(0.0,98.0,minf(car.x-134,1402-car.x))
	var size_factor := lerpf(0.70,1.0,daylight)
	var coat := Color(PAINT[driver%PAINT.size()]).darkened(0.36*(1.0-daylight))
	var pos := Vector2(car.x,284 if car.eastbound else 262)
	var dir := 1.0 if car.eastbound else -1.0
	draw_set_transform(pos,0.0,Vector2(dir,1)*size_factor)
	box(Rect2(-37,-6,77,8),Color("24143189"),4)
	var roof := -34.0 if driver%2 == 0 else -31.0
	poly([Vector2(-36,-15),Vector2(-26,roof),Vector2(16,roof),Vector2(30,-17)],INK)
	poly([Vector2(-33,-16),Vector2(-25,roof+2),Vector2(15,roof+2),Vector2(27,-16)],coat)
	poly([Vector2(-30,-16),Vector2(-24,roof+5),Vector2(13,roof+5),Vector2(24,-16)],Color("c4eeeb"))
	line(-21,roof+4,12,roof+4,Color("fffae8"),1.8)
	for i in car.ids.size():
		var seat: int = 12-15*i
		disc(seat,roof+10,5,INK)
		var rider := person_color(car.ids[i])
		disc(seat,roof+10,3.8,rider)
		disc(seat+1,roof+9,1.3,rider.lightened(0.6))
		line(seat,roof+14,seat,-14,rider,5)
	for x in [-11,4]:
		line(x,roof+4,x,-15,INK,1.8)
	box(Rect2(-38,-18,77,14),coat,5,INK,2)
	box(Rect2(-36,-10,72,5),coat.darkened(0.25),2)
	line(-32,-16,33,-16,coat.lightened(0.44),2)
	line(-9,-14,-9,-7,coat.darkened(0.30),1.2)
	line(-6,-13,-2,-13,INK,1.6)
	box(Rect2(-38,-15,5,7),Color("f73429"),2,INK,1)
	box(Rect2(32,-15,7,5),Color("fff4b6"),2,INK,1)
	if state.dark > 0.1:
		poly([Vector2(39,-13),Vector2(77,-16),Vector2(78,1),Vector2(39,-9)],Color(1.0,0.87,0.52,0.27*state.dark))
	for x in [-23,24]:
		disc(x,-6,7,INK)
		disc(x,-6,4,Color("cbdadd"))
		disc(x,-6,2,Color("667784"))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
