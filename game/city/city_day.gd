class_name CityDay
extends RefCounted

const END := 1440
const SITES := [&"office",&"school",&"cafe",&"park",&"workshop",&"market",&"stop_market",&"stop_office",&"walk",&"bus",&"garage_west",&"garage_east",&"car"]
const GARAGES := [&"garage_west",&"garage_east"]
const DRIVE_TIME := 14
const CAR_SEATS := 3
const STOPS := {&"market":&"stop_market",&"office":&"stop_office"}

var minute := 0
var people := {}
var places := {}
var members := {}
var walks := {}
var queues := {}
var seats := []
var cars := {}
var car_limit := CAR_SEATS
var last_full := -1
var routes := Routes.new()
var health := Outbreak.new()
var stats := HealthStats.new()
var cohorts := {}
var _departures := {}
var _arrivals := {}
var _next := {}
var _destinations := {}

func reset(seed_value: int, roster: Dictionary = {}, initial: Dictionary = {}) -> void:
	minute = 0
	last_full = -1
	people = Population.generate(seed_value) if roster.is_empty() else roster.duplicate(true)
	health.reset(seed_value,people.keys(),initial)
	cohorts = Encounters.prepare(people)
	places = {}
	walks = {}
	queues = {&"market":[],&"office":[]}
	seats = [0,0,0,0,0]
	cars = {}
	car_limit = CAR_SEATS
	_departures.clear()
	_arrivals.clear()
	_next.clear()
	_destinations.clear()
	for id in people:
		places[id] = people[id].home
		_next[id] = 0
		_schedule(id)
	_rebuild_members()
	for id in initial:
		if health.phase.get(id) == &"D":
			_retire(id)
	stats = HealthStats.new()
	stats.record(0,health.phase)

func _schedule(id: int) -> void:
	var index: int = _next[id]
	if index >= people[id].plan.size():
		return
	# Late travellers finish the current journey before the next can start.
	var when := maxi(people[id].plan[index].at,minute+1)
	if not _departures.has(when):
		_departures[when] = []
	_departures[when].append(id)

func advance_minutes(count: int) -> void:
	for tick in range(minute+1,mini(minute+count,END)+1):
		minute = tick
		for id in health.advance_due(tick):
			_retire(id)
		_tick()
		if not health.due.is_empty():
			health.meet(tick,Encounters.groups(self))
		stats.record(tick,health.phase)

func _move(id: int, target: StringName) -> void:
	# Keep the occupancy index in sync, including homes whose last resident left.
	members[places[id]].erase(id)
	places[id] = target
	members[target].append(id)

func _retire(id: int) -> void:
	# Resolve removals before any arrivals or departures due this minute.
	if walks.has(id):
		_arrivals[walks[id].finish].erase(id)
		walks.erase(id)
	for departures in _departures.values():
		departures.erase(id)
	_destinations.erase(id)
	_next.erase(id)
	for queue in queues.values():
		queue.erase(id)
	var seat := seats.find(id)
	if seat >= 0:
		seats[seat] = 0
	if places[id] == &"car":
		for driver in cars.keys():
			var car: Dictionary = cars[driver]
			if not car.ids.has(id):
				continue
			car.ids.erase(id)
			if id == driver:
				cars.erase(driver)
				if not car.ids.is_empty():
					cars[car.ids[0]] = car
			break
	_move(id,&"inactive")

func _tick() -> void:
	var bus := Line1.service(minute)
	if bus.arrival:
		for i in seats.size():
			var id: int = seats[i]
			if id != 0:
				seats[i] = 0
				_walk(id,STOPS[bus.stop],_destinations[id],5 if bus.stop == &"office" else 8)
	if _arrivals.has(minute):
		var arrivals: Array = _arrivals[minute]
		arrivals.sort()
		for id in arrivals:
			var target: StringName = walks[id].target
			walks.erase(id)
			_move(id,target)
			if target == &"stop_market" or target == &"stop_office":
				queues[&"market" if target == &"stop_market" else &"office"].append(id)
			elif not target in GARAGES:
				_destinations.erase(id)
				_schedule(id)
		_arrivals.erase(minute)
	if _departures.has(minute):
		for id in _departures[minute]:
			var leg: Dictionary = people[id].plan[_next[id]]
			_next[id] += 1
			_destinations[id] = leg.target
			if leg.has("garage"):
				_walk(id,places[id],leg.garage)
			elif leg.bus and minute < Line1.LAST:
				var homeward: bool = places[id] == &"office"
				_walk(id,places[id],&"stop_office" if homeward else &"stop_market",5 if homeward else 8)
			else:
				_walk(id,places[id],leg.target)
		_departures.erase(minute)
	_drive()
	var waiting: Array = queues[bus.stop]
	# Stagger boarding, then take everyone who fits before closing the doors.
	while bus.open and not waiting.is_empty():
		var seat := seats.find(0)
		if seat < 0:
			break
		var id: int = waiting.pop_front()
		seats[seat] = id
		_move(id,&"bus")
		if not bus.last_call:
			break
	if bus.departure and not waiting.is_empty() and not seats.has(0) and minute+25 < Line1.LAST:
		last_full = minute
	if minute >= Line1.LAST:
		for queue in queues.values():
			for id in queue:
				_walk(id,places[id],_destinations[id])
			queue.clear()

func set_car_limit(limit: int) -> void:
	car_limit = clampi(limit,1,CAR_SEATS)

func _drive() -> void:
	# Each vehicle is identified by its driver. Park first, then walk to the
	# destination stored for each individual, including separate home addresses.
	for driver in cars.keys():
		var car: Dictionary = cars[driver]
		if minute == car.start + DRIVE_TIME:
			var garage := &"garage_east" if car.eastbound else &"garage_west"
			for id in car.ids:
				_walk(id,garage,_destinations[id])
			cars.erase(driver)
	# The garage membership is already ordered by arrival time and ID.
	# A change of capacity affects departures only, never active passengers.
	for garage in GARAGES:
		var waiting: Array = members[garage]
		var eastbound: bool = garage == &"garage_west"
		if waiting.is_empty() or (minute + (0 if eastbound else 1)) % car_limit != 0:
			continue
		var ids := waiting.slice(0,car_limit)
		# Keep the original vehicle's paint and shape if somebody takes the wheel.
		cars[ids[0]] = {"start":minute,"eastbound":eastbound,"ids":ids,"style":ids[0]}
		for id in ids:
			_move(id,&"car")

func _walk(id: int, origin: StringName, target: StringName, duration := 0) -> void:
	var points := routes.path(origin,target)
	var length := Routes.distance(points)
	if duration == 0:
		duration = clampi(ceili(length/56.0),5,32)
	var finish := minute + duration
	_move(id,&"walk")
	walks[id] = {"start":minute,"finish":finish,"target":target,"points":points,"length":length}
	if not _arrivals.has(finish):
		_arrivals[finish] = []
	_arrivals[finish].append(id)

func _rebuild_members() -> void:
	members = {&"inactive":[]}
	for site in SITES:
		members[site] = []
	for id in places:
		var site: StringName = places[id]
		if not members.has(site):
			members[site] = []
		members[site].append(id)

## Live indices, read-only to consumers. Use snapshot for comparisons over time.
func state() -> Dictionary:
	return {"minute":minute,"places":places,"members":members,
		"phase":health.phase,"due":health.due,"rng_state":health.rng.state,
		"sick_curve":stats.sick_curve,"exposed_curve":stats.exposed_curve,"ever_sick":stats.ever_sick,
		"walks":walks,"queues":queues,"seats":seats,"next":_next,
		"destinations":_destinations,"last_full":last_full,"cars":cars,"car_limit":car_limit}

func snapshot() -> Dictionary:
	var s := state()
	s.people = people
	return s.duplicate(true)
