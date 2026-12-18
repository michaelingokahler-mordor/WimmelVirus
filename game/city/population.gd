class_name Population
extends RefCounted
## Times are minutes since 06:00. Each home has a distinct household ID.

const SIZE := 2500

static func generate(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var residents := {}
	var remaining := 0
	var household := 0
	for id in range(1, SIZE + 1):
		if remaining == 0:
			household += 1
			remaining = rng.randi_range(1, 4)
		remaining -= 1
		var home := StringName("home_%04d" % household)
		var chance := rng.randf()
		var role := &"work"
		var goal := &"office"
		var plan: Array = []
		var mode := &"walk"
		if id <= 25:
			# The first six commuters arrive one minute apart. Later groups travel in waves.
			mode = &"bus"
			var departure := 46 + id - 1
			if id == 6:
				departure = 74
			elif id == 7:
				departure = 51
			elif id > 7:
				departure = 75 + int((id-8)/5.0)*30 + rng.randi_range(0, 5)
			var lunch := 359 if id == 7 else rng.randi_range(333, 390)
			var evening := 578 + int((id-1)/5.0)*30 + rng.randi_range(0, 6)
			plan = [leg(departure,goal,true), leg(lunch,&"cafe"), leg(lunch+38,goal), leg(evening,home,true)]
		elif chance < 0.18:
			role = &"pupil"
			goal = &"school"
			var end := rng.randi_range(400, 565)
			plan = [leg(rng.randi_range(42,120),goal), leg(end,home)]
			if rng.randf() < 0.6:
				plan.append_array([leg(end+45,&"park"), leg(end+120,home)])
		elif chance < 0.64:
			goal = &"office" if rng.randf() < 0.51 else &"workshop"
			var lunch := rng.randi_range(319,400)
			plan = [leg(rng.randi_range(10,216),goal)]
			if rng.randf() < 0.44:
				plan.append_array([leg(lunch,&"cafe" if id%2 else &"park"), leg(lunch+45,goal)])
			plan.append(leg(rng.randi_range(560,790),home))
		elif chance < 0.74:
			role = &"shift"
			goal = &"workshop"
			plan = [leg(rng.randi_range(380,535),goal), leg(rng.randi_range(920,1150),home)]
		elif chance < 0.8:
			role = &"night"
			goal = &"workshop"
			plan = [leg(rng.randi_range(900,1130),goal), leg(rng.randi_range(1270,1410),home)]
		else:
			role = &"local"
			goal = &"park" if id%2 else &"cafe"
			var out := rng.randi_range(100,300)
			var visit := rng.randi_range(440,730)
			plan = [leg(out,goal), leg(out+65,home), leg(visit,&"market"), leg(visit+65,home)]
		residents[id] = {"home": home, "role": role, "goal": goal, "mode": mode, "plan": plan}
	return residents

static func leg(at: int, target: StringName, by_bus := false) -> Dictionary:
	return {"at": at, "target": target, "bus": by_bus}
