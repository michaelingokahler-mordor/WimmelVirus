extends SceneTree

# Godot may continue running after a script error. Report those as test failures.
class TestLog extends Logger:
	var errors: Array[String] = []

	func _log_error(_function: String, file: String, number: int, code: String, rationale: String,
			_editor: bool, kind: int, _traces: Array[ScriptBacktrace]) -> void:
		if kind != ERROR_TYPE_WARNING:
			errors.append("%s:%d %s" % [file,number,rationale if rationale else code])

var failures: Array[String] = []
var test_log := TestLog.new()

func _initialize() -> void:
	OS.add_logger(test_log)
	run.call_deferred()

func run() -> void:
	await test_layout()
	test_trip()
	await test_controls()
	test_targets()
	await test_navigation()
	await test_view_independence()
	await test_paused_navigation()
	await test_restart()
	await test_stationary_pointer()
	test_population()
	test_full_bus()
	OS.remove_logger(test_log)
	failures.append_array(test_log.errors)
	for failure in failures:
		printerr("FAIL ", failure)
	if failures.is_empty():
		print("M2-Tests OK")
	quit(0 if failures.is_empty() else 1)

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func test_layout() -> void:
	for resolution in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var viewport := SubViewport.new()
		viewport.size = resolution
		root.add_child(viewport)
		var main = load("res://main.tscn").instantiate()
		viewport.add_child(main)
		await process_frame
		var bounds := Rect2(Vector2.ZERO, resolution)
		var occupied: Array[Rect2] = []
		var area := 0.0
		for region in ["Table", "Sidebar", "Ticker"]:
			var control = main.get_node_or_null(region)
			if not control is Control:
				check(false, "test_layout: missing " + region)
				continue
			var rect: Rect2 = control.get_global_rect()
			check(rect.has_area() and bounds.encloses(rect), "test_layout: outside window " + region)
			for other in occupied:
				check(not rect.intersects(other), "test_layout: overlap " + region)
			area += rect.get_area()
			occupied.append(rect)
		check(is_equal_approx(area, bounds.get_area()), "test_layout: gaps at %s" % resolution)
		viewport.free()

func test_trip() -> void:
	if not ResourceLoader.exists("res://city/trip.gd"):
		check(false, "test_trip: kein Fahrplan")
		return
	var trip = load("res://city/trip.gd").new()
	var initial: Dictionary = trip.snapshot()
	var previous := 0.0
	for t in [5, 9, 10, 15, 24, 25, 30]:
		trip.advance(t - previous)
		var current: Dictionary = trip.snapshot()
		var expected := "stop" if t < 10 else ("bus" if t < 25 else ("walk" if t < 30 else "office"))
		check(current.places.get(7) == expected, "test_trip: Tasche bei %s" % t)
		check(current.places.size() == initial.places.size(), "test_trip: Person fehlt")
		if t == 5:
			check(current.places.values().count("stop") == 3, "test_trip: drei Wartende")
		previous = t
	var finish = trip.snapshot()
	trip.reset()
	check(trip.snapshot() == initial, "test_trip: Neustart")
	trip.advance(9.0)
	var before: Dictionary = trip.snapshot()
	trip.advance(2.0)
	var after: Dictionary = trip.snapshot()
	check(before.places[7] == "stop" and after.places[7] == "bus", "test_trip: Einstieg übersprungen")
	check(after.places.values().count("bus") == before.places.values().count("bus") + 1, "test_trip: falsche Belegung")
	check(before.bus_position == after.bus_position, "test_trip: Bus rollt beim Einsteigen")
	check(after.queue[4] == initial.queue[3], "test_trip: Schlange rückt über den Einstieg hinaus")
	trip.advance(25.0)
	check(trip.snapshot() == finish, "test_trip: Endzustand hängt von Schrittgröße ab")

func test_controls() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	if not main.has_method("advance_time"):
		check(false, "test_controls: Spieluhr fehlt")
	else:
		main.advance_time(5.0)
		main.get_node("%Pause").pressed.emit()
		var held = main.trip.snapshot()
		main.advance_time(4.0)
		check(main.trip.snapshot() == held, "test_controls: Pause läuft weiter")
		check(main.get_node("Table").street.state == held, "test_controls: Anzeige passt nicht zur Uhr")
		main.get_node("%Double").pressed.emit()
		main.advance_time(2.5)
		check(main.trip.snapshot().places[7] == "bus", "test_controls: 2×")
		main.get_node("%Reset").pressed.emit()
		check(main.trip.snapshot().elapsed == 0.0, "test_controls: Neustart")
		main.get_node("%Double").pressed.emit()
		main.advance_time(15.0)
		check(main.trip.snapshot().places[7] == "office", "test_controls: Ende bei 2×")
		check(main.get_node("%Double").disabled, "test_controls: Zeitraffer nach Fahrtende")
		main.get_node("%Reset").pressed.emit()
		check(not main.get_node("%Double").disabled, "test_controls: Neustart ohne Geschwindigkeitswahl")
	main.free()

func test_targets() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	var table = main.get_node("Table")
	if not table.has_method("target_at"):
		check(false, "test_targets: Klickflächen fehlen")
	else:
		main.advance_time(5)
		var unit: Vector2 = table.size / Vector2(1536,1024)
		check(table.target_at(Vector2(446,785)*unit) == &"bus", "test_targets: Fahrzeug")
		check(table.target_at(Vector2(380,638)*unit) == &"stop", "test_targets: Dach")
		for y in [734,735,736]:
			var expected := &"stop" if y < 735 else &"bus"
			check(table.target_at(Vector2(380,y)*unit) == expected, "test_targets: Kante %d" % y)
		check(table.target_at(Vector2(760,813)*unit) == &"", "test_targets: Straße")
		check(table.target_at(Vector2(1240,425)*unit) == &"office", "test_targets: Büro")
		main.advance_time(19)
		check(table.target_at(Vector2(446,785)*unit) == &"", "test_targets: Bus schon weiter")
		check(table.target_at(Vector2(1125,785)*unit) == &"bus", "test_targets: Bus am Büro")
	main.free()

func click_at(point: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = down
		root.push_input(event,true)

func test_navigation() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	var nav = main.get_node_or_null("Table/Navigation")
	if nav == null:
		check(false, "test_navigation: Navigation fehlt")
		main.free()
		return
	await process_frame
	main.advance_time(2.0)
	var table = main.get_node("Table")
	var unit: Vector2 = table.size / Vector2(1536,1024)
	var point: Vector2 = main.trip.snapshot().bus_position - Vector2(0,59)
	click_at(point*unit)
	click_at(point*unit)
	nav.open_detail(&"office")
	await create_timer(0.7).timeout
	check(nav.active == &"bus" and not nav.moving, "test_navigation: Doppelklick")
	check(nav.get_child_count() == 1, "test_navigation: gestapelte Ansichten")
	click_at(Vector2(1240,425)*unit)
	check(nav.active == &"bus", "test_navigation: Klick trifft die Stadt im Hintergrund")
	nav.back_to_table()
	await create_timer(0.7).timeout
	check(nav.active == &"" and not nav.moving and nav.get_child_count() == 0, "test_navigation: zurück")
	main.free()

func test_view_independence() -> void:
	var plain = load("res://main.tscn").instantiate()
	var touring = load("res://main.tscn").instantiate()
	for game in [plain,touring]:
		root.add_child(game)
		game.set_process(false)
	var nav = touring.get_node("Table/Navigation")
	var visits := {5:&"stop",12:&"bus",18:&"office"}
	for second in range(1,31):
		plain.advance_time(1.0)
		touring.advance_time(1.0)
		if visits.has(second):
			nav.open_detail(visits[second])
			await create_timer(0.6).timeout
			check(nav.active == visits[second] and not nav.moving, "test_view_independence: Ort %d" % second)
		var reference: Dictionary = plain.trip.snapshot()
		if nav.detail:
			check(nav.detail.state == reference, "test_view_independence: Anzeige %d" % second)
		if second in [11,16,30]:
			nav.back_to_table()
			await create_timer(0.6).timeout
			check(nav.active == &"" and not nav.moving, "test_view_independence: Rückkehr %d" % second)
		check(touring.trip.snapshot() == reference, "test_view_independence: Abweichung bei %d" % second)
	plain.free()
	touring.free()

func test_paused_navigation() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.advance_time(12)
	var nav = main.get_node("Table/Navigation")
	var before: Dictionary = main.trip.snapshot()
	click_at(Vector2(1056,556))
	main.set_process(true)
	nav.open_detail(&"bus")
	await create_timer(0.6).timeout
	check(nav.active == &"bus" and not nav.moving, "test_paused_navigation: Hinfahrt hängt")
	check(main.trip.snapshot() == before, "test_paused_navigation: Zeit im Bus verstrichen")
	click_at(Vector2(107,38))
	await create_timer(0.6).timeout
	main.set_process(false)
	check(nav.active == &"" and not nav.moving, "test_paused_navigation: Rückweg hängt")
	check(main.trip.snapshot() == before, "test_paused_navigation: Fahrt bei Pause verändert")
	click_at(Vector2(1140,556))
	main.advance_time(18.0)
	check(main.trip.snapshot().places[7] == "office", "test_paused_navigation: Fortsetzen")
	main.free()

func test_restart() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	var initial: Dictionary = main.trip.snapshot()
	var nav = main.get_node("Table/Navigation")
	var world = main.get_node("Table/World")
	var original: Transform2D = world.transform
	for phase in ["office","opening","returning"]:
		main.advance_time(30)
		nav.open_detail(&"office")
		await create_timer(0.18 if phase == "opening" else 0.6).timeout
		if phase == "returning":
			nav.back_to_table()
			await create_timer(0.18).timeout
		click_at(Vector2(1130,614))
		check(not nav.visible and world.visible and not nav.moving, "test_restart: Übersicht fehlt " + phase)
		await create_timer(0.55).timeout
		check(nav.active.is_empty() and not nav.detail and world.transform.is_equal_approx(original),
				"test_restart: alter Zoom läuft nach " + phase)
		check(main.trip.snapshot() == initial and main.speed == 1, "test_restart: Uhr " + phase)
	main.free()

func test_stationary_pointer() -> void:
	# SubViewport remembers the synthetic pointer even when the OS mouse is elsewhere.
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280,720)
	root.add_child(viewport)
	var main = load("res://main.tscn").instantiate()
	viewport.add_child(main)
	main.set_process(false)
	main.advance_time(30)
	var table = main.get_node("Table")
	var nav = table.get_node("Navigation")
	nav.open_detail(&"bus")
	await create_timer(0.55).timeout
	nav.back_to_table()
	await create_timer(0.15).timeout
	var event := InputEventMouseMotion.new()
	event.position = Vector2(796,320)
	viewport.push_input(event,true)
	await create_timer(0.48).timeout
	check(table.hovered == &"office", "test_stationary_pointer: Umriss fehlt nach Rückkehr")
	viewport.free()

func check_population(s: Dictionary, expected_ids: Array) -> void:
	var all_ids := []
	for place in s.members:
		for id in s.members[place]:
			all_ids.append(id)
			if s.places.get(id) != place:
				check(false,"Belegung widerspricht Ort von %s" % id)
				return
	all_ids.sort()
	check(all_ids == expected_ids and s.places.size() == expected_ids.size(), "Fehlende oder doppelte Bewohner bei %s" % s.minute)

func test_population() -> void:
	if not ResourceLoader.exists("res://city/city_day.gd"):
		check(false, "test_population: Stadtbestand fehlt")
		return
	var day = load("res://city/city_day.gd").new()
	var other = load("res://city/city_day.gd").new()
	day.reset(42)
	other.reset(42)
	var s: Dictionary = day.snapshot()
	check(s.people.size() == 2500, "test_population: Einwohnerzahl")
	check_population(s, range(1,2501))
	check(s == other.snapshot(), "test_population: Startwert")
	for id in s.people:
		var resident: Dictionary = s.people[id]
		check(s.places[id] == resident.home and not resident.plan.is_empty(), "test_population: Haushalt oder Plan fehlt")
		var last := -1
		for leg in resident.plan:
			check(leg.at > last and leg.at < 1440, "test_population: Reihenfolge")
			last = leg.at
	check(s.people[7].mode == &"bus" and s.people[7].goal == &"office", "test_population: Pendler mit Tasche")
	day.reset(43)
	check(s.people != day.snapshot().people, "test_population: Startwert wirkungslos")
	check(s == other.snapshot(), "test_population: alter Stand verändert")
	day.reset(42)
	check(s == day.snapshot(), "test_population: Neustart")
	s.people[7].plan.clear()
	check(not day.snapshot().people[7].plan.is_empty(), "test_population: veränderliche Referenz")

func commuter(at: int, back := 110) -> Dictionary:
	return {"home": &"home_0001", "role": &"work", "goal": &"office", "mode": &"bus",
		"plan": [Population.leg(at,&"office",true),Population.leg(back,&"home_0001",true)]}

func check_transit(s: Dictionary) -> void:
	for stop in [&"market",&"office"]:
		var ids: Array = s.queues[stop].duplicate()
		ids.sort()
		var occupants: Array = s.members["stop_"+stop].duplicate()
		occupants.sort()
		check(ids == occupants, "Haltestelle %s bei %d" % [stop,s.minute])
	var aboard: Array = s.seats.filter(func(id): return id != 0)
	aboard.sort()
	var passengers: Array = s.members.bus.duplicate()
	passengers.sort()
	check(aboard == passengers and s.seats.size() == 5, "Sitzplätze bei %d" % s.minute)
	check(s.walks.size() == s.members.walk.size(), "Fußwege bei %d" % s.minute)

func test_full_bus() -> void:
	var day := CityDay.new()
	if not day.has_method("advance_minutes"):
		check(false, "test_full_bus: Fahrplan fehlt")
		return
	var small := {}
	for id in [1,2,3,4,5,7]:
		small[id] = commuter(46 + small.size(),136)
	var reference := CityDay.new()
	day.reset(42,small)
	reference.reset(42,small)
	for t in [59,65,75,90,105,110,140,170,210,218]:
		day.advance_minutes(t - day.minute)
		while reference.minute < t:
			reference.advance_minutes(1)
			var s := reference.snapshot()
			check_population(s,[1,2,3,4,5,7])
			check_transit(s)
		check(day.snapshot() == reference.snapshot(), "test_full_bus: Zeitsprung bis %s" % t)
		var now := day.snapshot()
		if t == 59:
			check(now.queues.market == [1,2,3,4,5,7], "test_full_bus: Ankunftsfolge")
			check(now.members.get(&"home_0001",null) == [], "test_full_bus: leere Wohnung fehlt")
		if t == 65:
			check(now.last_full == 65, "test_full_bus: Meldung bei Abfahrt")
			check(now.seats == [1,2,3,4,5] and now.queues.market == [7], "test_full_bus: sechster Fahrgast")
		if t == 90:
			check(now.seats.count(7) == 1, "test_full_bus: nächster Bus")
		if t == 105:
			check(now.places[7] == &"walk", "test_full_bus: Ausstieg")
		if t == 110:
			check(now.places[7] == &"office", "test_full_bus: Büro")
		if t == 210:
			check(now.places[7] == &"walk" and now.members.home_0001.size() == 5, "test_full_bus: zweiter Rückweg")
		if t == 218:
			check(now.members.home_0001.size() == 6, "test_full_bus: Heimfahrt")
	day.reset(42,{9:commuter(47), 3:commuter(47)})
	day.advance_minutes(60)
	check(day.snapshot().seats[0] == 3, "test_full_bus: Gleichstand")
	day.reset(42,{1:commuter(47,889)})
	day.advance_minutes(900)
	check(day.snapshot().places[1] == &"walk", "test_full_bus: letzter Bus verpasst")
	day.advance_minutes(80)
	check(day.snapshot().places[1] == &"home_0001", "test_full_bus: Heimweg zu Fuß")
	day.reset(42,{1:commuter(200)})
	day.advance_minutes(65)
	check(day.snapshot().members.bus.is_empty(), "test_full_bus: leerer Halt")
