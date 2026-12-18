class_name CityFrame
extends RefCounted
## Only the occupancy lists relevant to the visible town change on the minute.
## The city owns routes and seats. Camera motion consumes no simulated time.

var _minute := -1
var _fixed: Dictionary
var _slots := {}

# Visible windows, outdoor tables, schoolyard, park and open market.
const SLOTS := {
	&"school":[[686,218],[721,221],[759,214],[800,221],[838,216],[709,234],[781,233],[825,234]],
	&"workshop":[[1293,214],[1316,224],[1338,215],[1269,175],[1351,190],[1380,181]],
	&"cafe":[[318,622],[349,619],[413,622],[263,664],[488,667],[504,640],[231,676],[479,633]],
	&"park":[[661,386],[694,427],[717,428],[801,440],[855,430],[920,442],[900,423],[778,452],[674,461],[868,463],[895,462],[638,401],[657,414],[700,458]],
	&"market":[[550,593],[581,572],[604,587],[558,632],[607,551],[960,553],[637,572],[648,651],[667,665],[645,611],[609,621],[876,563],[912,594],[935,613],[898,639],[923,552],[973,596],[849,663],[890,674],[828,549],[697,528],[804,667],[724,650],[756,661]]
}

static func _add_people(target: Dictionary, site: StringName, ids: Array, slots: Array) -> void:
	for i in ids.size():
		if ids[i]:
			target[ids[i]] = {"site":site, "pos":Vector2(slots[i][0],slots[i][1])}

static func clock_text(t: int) -> String:
	var minutes := (t+360)%1440
	return "%02d:%02d" % [floori(minutes/60.0),minutes%60]

func _occupants(day: CityDay, site: StringName, capacity: int) -> Array:
	# Keep positions while people stay. Zero denotes a vacancy, as on the bus.
	var result: Array = _slots.get(site,[]).duplicate()
	result.resize(capacity)
	for i in capacity:
		if day.places.get(result[i]) != site:
			result[i] = 0
	# Reserve the unobstructed final spot whenever the yellow bag is present.
	if day.places.get(7) == site:
		result[-1] = 7
	var free := result.find(0)
	for id in day.members[site]:
		if free < 0:
			break
		if not result.has(id):
			result[free] = id
			free = result.find(0,free+1)
	_slots[site] = result
	return result

func sync_minute(day: CityDay) -> void:
	if _minute == day.minute:
		return
	if day.minute < _minute:
		_slots.clear()
	var m := day.members
	var away: int = m.school.size()+m.office.size()+m.workshop.size()+m.cafe.size()+m.market.size()+m.park.size()
	var out: int = m.walk.size()+m.bus.size()+m.stop_market.size()+m.stop_office.size()
	out += m.car.size()+m.garage_west.size()+m.garage_east.size()
	var counts := {"stop":m.stop_market.size(),"office":m.office.size(),"bus":m.bus.size(),
		"cars":day.cars.size(),"riders":m.car.size(),"west":m.garage_west.size(),"east":m.garage_east.size(),
		"inactive":m.inactive.size(),"home":day.people.size()-out-away-m.inactive.size(),"away":away,"out":out}
	var still := {}
	var office := _occupants(day,&"office",12)
	for i in office.size():
		if not office[i]:
			continue
		var feet := Vector2(1155+52*(i%4),524+54*floori(i/4.0))
		still[office[i]] = {"site":&"office","pos":feet}
	for site in SLOTS:
		_add_people(still,site,_occupants(day,site,SLOTS[site].size()),SLOTS[site])
	var previous: Array = day.queues.market
	var boarded := []
	if _minute >= 0 and _minute == day.minute-1:
		previous = _fixed.queues.market
		for id in day.seats:
			if id and not _fixed.seats.has(id):
				boarded.append(id)
	# Only the public colours travel to the renderer. An E looks exactly like S.
	var status := day.health.phase.duplicate()
	for id in day.health.due:
		if status[id] == &"E":
			status[id] = &"S"
	_fixed = {"minute":day.minute,"time":clock_text(day.minute),"counts":counts,
		"status":status,"health":day.stats.public_counts(),"curve":day.stats.sick_curve.duplicate(),
		"local_sick":{"stop":HealthStats.sick_here(m.stop_market,status),
			"bus":HealthStats.sick_here(m.bus,status),"office":HealthStats.sick_here(m.office,status)},
		"previous_market":previous.duplicate(),"boarded":boarded,
		"focus":day.places.get(7,&""),"office":office,"still":still,
		"queues":day.queues.duplicate(true),"seats":day.seats.duplicate(),"last_full":day.last_full}
	_minute = day.minute

func build(day: CityDay, fraction: float) -> Dictionary:
	sync_minute(day)
	var frame := _fixed.duplicate()
	var service := Line1.service(day.minute,fraction)
	frame.bus_position = service.position
	frame.door = smoothstep(0.0,0.35,day.minute%15+fraction) if service.open else 0.0
	frame.service = service
	frame.now = day.minute + fraction
	frame.dark = smoothstep(770,910,frame.now) * (1.0-smoothstep(1370,1440,frame.now))
	var sources := {}
	frame.cars = []
	frame.car_limit = day.car_limit
	for driver in day.cars:
		var car: Dictionary = day.cars[driver]
		var travel: float = (frame.now-car.start)/CityDay.DRIVE_TIME
		var x := lerpf(134.0,1402.0,travel if car.eastbound else 1.0-travel)
		frame.cars.append({"ids":car.ids.duplicate(),"style":car.style,"x":x,"eastbound":car.eastbound})
		for id in car.ids:
			sources[id] = &"car"
	var silhouettes := []
	for id in frame.still:
		var item: Dictionary = frame.still[id]
		sources[id] = item.site
		silhouettes.append({"id":id,"pos":item.pos,"walking":false,"child":day.people[id].role == &"pupil"})
	for stop in frame.queues:
		for id in frame.queues[stop].slice(0,9):
			sources[id] = CityDay.STOPS[stop]
	for i in frame.seats.size():
		var id: int = frame.seats[i]
		var x: float = frame.bus_position.x - Line1.SCALE*Line1.seat_x(i)
		if id and x >= Line1.LEFT and x < Line1.RIGHT:
			sources[id] = &"bus"
	var occupied := {}
	if day.walks.has(7):
		_add_walker(day,7,frame.now,occupied,silhouettes,sources)
	for id in day.walks:
		if id != 7:
			_add_walker(day,id,frame.now,occupied,silhouettes,sources)
	silhouettes.sort_custom(func(a,b): return a.pos.y < b.pos.y)
	frame.figures = silhouettes
	frame.sources = sources
	frame.visible_ids = sources.keys()
	return frame

func _add_walker(day: CityDay, id: int, now: float, occupied: Dictionary, figures: Array, sources: Dictionary) -> void:
	var pos := Routes.position_on(day.walks[id],now)
	# Four pedestrian underpasses connect the two sides of the upper road.
	if pos.y > 241 and pos.y < 302:
		return
	var jitter := Vector2((id*23)%31 - 15,(id*13)%31 - 15)
	if pos.y <= 241:
		jitter.y = minf(jitter.y,240-pos.y)
	pos += jitter
	# Only one body is readable at the same spot. Suppress the covered sprite
	# without changing its position, destination, membership or arrival time.
	var scaled := pos / Vector2(10.5,13)
	var cell := Vector2i(scaled)
	for dx in [-1,0,1]:
		for dy in [-1,0,1]:
			var neighbor := cell+Vector2i(dx,dy)
			if occupied.has(neighbor) and (neighbor == cell or scaled.distance_squared_to(occupied[neighbor]) < 1.0):
				return
	occupied[cell] = scaled
	figures.append({"id":id,"pos":pos,"walking":true,"child":day.people[id].role == &"pupil"})
	sources[id] = &"walk"
