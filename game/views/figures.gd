extends "res://views/paint.gd"
## Origin at the feet. At scale 1 a standing figure is 100 units tall.

const Activity := preload("res://views/activity.gd")
const GREEN := Color("12945b")
const GREY := Color("707780")
var state: Dictionary

func person_color(id: int) -> Color:
	match state.status[id]:
		&"I": return RED
		&"R": return GREEN
		&"D": return GREY
	return BLUE

func actor(a: Dictionary, seated := false) -> void:
	person(a.id,a.pos,a.size,a.stride,seated,a.pose,a.beat,a.facing)

func person(id: int, feet: Vector2, factor: float, stride := 0.0, seated := false,
		pose: StringName = &"", beat := 0.0, facing := 1) -> void:
	draw_set_transform(feet, 0, Vector2(factor*facing, factor))
	var coat := person_color(id)
	var navy := coat.darkened(0.58)
	var y := 15.0 if seated else -absf(stride) * 2.5
	if not seated:
		box(Rect2(-20,-3,48,8), Color("3c282059"), 4)
	var joints := [
		Vector2(0,-71+y),Vector2(0,-39+y),
		Vector2(0,-66+y),Vector2(-16+stride*12,-43+y),
		Vector2(0,-66+y),Vector2(19-stride*10,-46+y),
		Vector2(0,-39+y),Vector2(-12-stride*7,-4+minf(0,stride)*6),
		Vector2(0,-39+y),Vector2(13+stride*7,-4-maxf(0,stride)*6),
	]
	if seated:
		joints[3] = Vector2(-11,-28)
		joints[5] = Vector2(18,-29)
		joints[7] = Vector2(-20,-23)
		joints[9] = Vector2(20,-23)
		joints.append_array([joints[7],Vector2(-17,-4),joints[9],Vector2(22,-4)])
	var lean := beat*1.7
	var props := Vector2.ZERO
	match pose:
		&"typing":
			lean = 5+beat
			joints[3] = Vector2(10,-39+3*beat)
			joints[5] = Vector2(31,-39-3*beat)
		&"talk":
			if id == 7:
				joints[3] = Vector2(-30-5*beat,-67+13*beat)
			else:
				joints[5] = Vector2(30+5*beat,-67+13*beat)
		&"cup":
			var sip := smoothstep(0.2,0.96,beat)
			props = Vector2(27-11*sip,-51+y-18*sip)
			joints[5] = props
		&"read", &"papers":
			props = Vector2(5,-52+y+2*beat)
			joints[3] = props+Vector2(-13,6)
			joints[5] = props+Vector2(13,6)
		&"phone":
			lean = 4+2*beat
			props = Vector2(21,-56+y+4*beat)
			joints[5] = props+Vector2(0,5)
		&"wait":
			joints[3] += Vector2(3*beat,5*beat)
		&"ride":
			joints[5] = Vector2(16+beat*2,-28+beat)
	for idx in [0,2,4]:
		joints[idx].x += lean
	for width in [13,8]:
		var color := navy if width == 13 else coat
		for i in range(0,joints.size(),2):
			draw_line(joints[i], joints[i+1], color, width, true)
			draw_circle(joints[i+1], width/2.0, color, true, -1, true)
	var head_y := -85+y+0.9*beat
	disc(lean,head_y,17,navy)
	disc(lean,head_y,14,coat)
	disc(lean-4,head_y-5,5,coat.lightened(0.55))
	if id != 7:
		match pose:
			&"cup":
				draw_arc(props+Vector2(7,0),5,-PI/2,PI/2,10,INK,2.4,true)
				box(Rect2(props-Vector2(7,7),Vector2(15,15)),PAPER,3,INK,1.8)
				line(props.x-5,props.y-2,props.x+6,props.y-2,Color("ef6852"),3)
			&"phone":
				box(Rect2(props-Vector2(5,9),Vector2(10,17)),Color("57edd9"),2,INK,2.4)
				disc(props.x,props.y+5,1.4,INK)
			&"read", &"papers":
				box(Rect2(props-Vector2(17,11),Vector2(34,22)),PAPER,2,INK,1.8)
				line(props.x-13,props.y-7,props.x+13,props.y-7,SUN,3)
				for h in [0,5]:
					line(props.x-13,props.y+h,props.x+6,props.y+h,TEAL,1.6)
	if id == 7:
		var hand: Vector2 = joints[5]
		var offset := Vector2(8,-48) if seated else hand + Vector2(2, 0)
		box(Rect2(offset-Vector2(9,3),Vector2(18,18)),Color.TRANSPARENT,5,INK,4)
		box(Rect2(offset-Vector2(18,-6),Vector2(38,28)),Color("ffe222"),5,INK,4)
		line(offset.x-13,offset.y+16,offset.x+14,offset.y+16,Color("e9910a"),4)
		box(Rect2(offset+Vector2(-3,12),Vector2(7,8)),INK,2)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
