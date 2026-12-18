extends RefCounted
## Detail choreography is a pure projection of city time and the actual IDs.
## Opening a scene late or while paused gives exactly the same poses.

static func _actor(id: int, x: float, y: float, size: float, pose: StringName,
		now: float, facing := 1, moving := false) -> Dictionary:
	return {"id":id,"pos":Vector2(x,y),"size":size,"pose":pose,"facing":facing,
		"beat":sin(now*1.65 + id*2.7),"stride":sin(now*4.9+id) if moving else 0.0}

static func _there_and_back(t: float, travel: float, wait: float) -> float:
	return smoothstep(0.0,travel,t)-smoothstep(travel+wait,2*travel+wait,t)

static func office(state: Dictionary) -> Array:
	var people := []
	var now: float = state.now
	for i in state.office.size():
		var id: int = state.office[i]
		if not id:
			continue
		match i:
			0,1:
				# The two seats by the windows.
				var pose := &"typing" if fmod(now+id,14.0) < 11.0 else &"cup"
				var clerk := _actor(id,222 if i == 0 else 706,398,1.05,pose,now)
				clerk.seated = true
				people.append(clerk)
			2:
				var t := fmod(now+id,21.0)
				var progress := _there_and_back(t,4.0,6.0)
				var moving := progress > 0 and progress < 1
				var pose := &"walk" if moving else (&"cup" if progress == 1 else &"read")
				people.append(_actor(id,392+166*progress,426,1.07,pose,now,-1 if t > 10 else 1,moving))
			3:
				people.append(_actor(id,205,524,1.28,&"typing",now))
			4,5:
				var left: bool = i == 4
				var speaking: bool = (fmod(now,8.0) < 4.0) == left
				people.append(_actor(id,675 if left else 834,493,1.2,
					&"talk" if speaking else &"cup",now,1 if left else -1))
			11:
				# The bag stays with its owner on the way across the room.
				var t := fmod(now+id,30.0)
				var progress := _there_and_back(t,8.5,6.5)
				var moving := progress > 0 and progress < 1
				people.append(_actor(id,352+243*progress,566,1.42,
					&"walk" if moving else &"talk",now,-1 if t >= 15.0 else 1,moving))
			_:
				# Colleagues take turns bringing papers to the front desk.
				if i != 6+floori(now/18.0)%5:
					continue
				var t := fmod(now,18.0)
				if t < 14:
					var progress := _there_and_back(t,3.8,6.4)
					var x := -35+150*progress
					if x >= -15:
						people.append(_actor(id,x,514,1.25,&"papers",now,-1 if t > 10.2 else 1,progress < 1))
	return people

static func queue(state: Dictionary) -> Array:
	var people := []
	var step := smoothstep(0.0,0.95,state.now-state.minute)
	var current: Array = state.queues.market
	for i in mini(current.size(),9):
		var id: int = current[i]
		var before: int = state.previous_market.find(id)
		var x := 282.0 + 80.0*i
		var old_x := x+92.0 if before < 0 else 282.0+80.0*before
		var moving := old_x != x and step < 1.0
		var pose := &"phone" if id%3 == 2 else &"wait"
		if i == 0 and state.service.open:
			pose = &"talk"
		people.append(_actor(id,lerpf(old_x,x,step),390,1.31,&"walk" if moving else pose,state.now,-1,moving))
	return people

static func passenger(state: Dictionary, seat: int) -> Dictionary:
	var id: int = state.seats[seat]
	var t: float = state.now-state.minute
	var arriving: bool = state.boarded.has(id) and t < 0.94
	var progress := smoothstep(0.0,0.94,t) if arriving else 1.0
	var x := lerpf(192,Line1.seat_x(seat),progress)
	var pose := &"read" if id%3 == 0 else (&"phone" if id%3 == 1 else &"ride")
	var rider := _actor(id,x,-127,1.72 if arriving else 1.95,
		&"walk" if arriving else pose,state.now,1 if arriving else -1,arriving)
	if not state.service.open and state.service.running:
		rider.pos.x += 3.2*sin(state.now*2.4+seat*0.36)
	return rider
