extends "res://views/paint.gd"
## Origin at the feet. At scale 1 a standing figure is 100 units tall.

func queue_stride(x: float) -> float:
	# Two steps per 65-unit gap. Standing passengers keep both feet on the ground.
	return 0.62 * sin((x - 465.0) * TAU / 32.5)

func person(id: int, feet: Vector2, factor: float, stride := 0.0, seated := false) -> void:
	draw_set_transform(feet, 0, Vector2(factor, factor))
	var navy := Color("102969")
	var y := 15.0 if seated else -absf(stride) * 2.5
	if not seated:
		box(Rect2(-20,-3,48,8), Color("3c282059"), 4)
	var joints := [
		Vector2(0,-71+y),Vector2(0,-39+y),
		Vector2(0,-66+y),Vector2(-16+stride*12,-43+y),
		Vector2(0,-66+y),Vector2(19-stride*10,-46+y),
		Vector2(0,-39+y),Vector2(-12-stride*12,-4),
		Vector2(0,-39+y),Vector2(13+stride*11,-4),
	]
	if seated:
		joints[3] = Vector2(-11,-28)
		joints[5] = Vector2(18,-29)
		joints[7] = Vector2(-20,-23)
		joints[9] = Vector2(20,-23)
		joints.append_array([joints[7],Vector2(-17,-4),joints[9],Vector2(22,-4)])
	for width in [13,8]:
		var color := navy if width == 13 else BLUE
		for i in range(0,joints.size(),2):
			draw_line(joints[i], joints[i+1], color, width, true)
			draw_circle(joints[i+1], width/2.0, color, true, -1, true)
	disc(0,-85+y,17,navy)
	disc(0,-85+y,14,BLUE)
	disc(-4,-90+y,5,Color("79baff"))
	if id == 7:
		var hand: Vector2 = joints[5]
		var offset := Vector2(8,-48) if seated else hand + Vector2(2, 0)
		box(Rect2(offset-Vector2(9,3),Vector2(18,18)),Color.TRANSPARENT,5,INK,4)
		box(Rect2(offset-Vector2(18,-6),Vector2(38,28)),Color("ffe222"),5,INK,4)
		line(offset.x-13,offset.y+16,offset.x+14,offset.y+16,Color("e9910a"),4)
		box(Rect2(offset+Vector2(-3,12),Vector2(7,8)),INK,2)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
