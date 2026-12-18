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
	test_left_loop()
	await test_controls()
	test_targets()
	await test_navigation()
	await test_view_independence()
	await test_paused_navigation()
	await test_restart()
	await test_stationary_pointer()
	test_population()
	test_full_bus()
	test_cars()
	test_stable_places()
	test_detail_motion()
	test_day_rollover()
	test_full_day()
	await test_morning_replay()
	test_reference_counts()
	await test_health_replay()
	test_health_day()
	test_office_counts()
	test_history()
	test_city_counters()
	test_retire_in_transit()
	test_encounter_groups()
	test_second_bus()
	test_health_phases()
	OS.remove_logger(test_log)
	failures.append_array(test_log.errors)
	for failure in failures:
		printerr("FAIL ", failure)
	if failures.is_empty():
		print("M3-Tests OK")
	quit(0 if failures.is_empty() else 1)

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func traffic_scene():
	var main = load("res://main.tscn").instantiate()
	main.initial_health = {}
	return main

func test_layout() -> void:
	for resolution in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		var viewport := SubViewport.new()
		viewport.size = resolution
		root.add_child(viewport)
		var main = traffic_scene()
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
		var panel = main.get_node("Sidebar/PanelArt")
		if not panel.has_method("chart_points"):
			check(false, "test_layout: Krankheitsverlauf fehlt")
		else:
			var plot: Rect2 = panel.PLOT
			check(Rect2(0,0,282,290).encloses(plot), "test_layout: Diagramm außerhalb der Statistik")
			for label in panel.LABELS:
				var width: float = panel.face(600).get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
				check(width < 154, "test_layout: zu lang " + label)
			for series in [[0],[0,0,0],[2500],[0,2500,0]]:
				var points: PackedVector2Array = panel.chart_points(PackedInt32Array(series))
				check(points.size() == series.size(),"test_layout: Kurvenpunkte")
				for point in points:
					check(plot.grow(0.01).has_point(point), "test_layout: Punkt außerhalb " + str(point))
		viewport.free()

func test_trip() -> void:
	var day := CityDay.new()
	day.reset(42)
	var expected := {59:&"stop_market",65:&"stop_market",89:&"stop_market",90:&"bus",
		105:&"walk",110:&"office",390:&"cafe",870:day.people[7].home}
	for t in expected:
		day.advance_minutes(t - day.minute)
		check(day.places[7] == expected[t], "test_trip: Tasche bei %s" % t)
	day.reset(42)
	day.advance_minutes(89)
	var before := day.snapshot()
	day.advance_minutes(2)
	check(before.queues.market.has(7) and day.seats.count(7) == 1, "test_trip: Einstieg übersprungen")

func test_left_loop() -> void:
	var previous: float = Line1.MARKET.x
	var wraps := 0
	for tick in range(600,901):
		var service := Line1.service(floori(tick/10.0),(tick%10)/10.0)
		var x: float = service.position.x
		if x > previous:
			if previous >= -100 or x <= 1636:
				check(false,"test_left_loop: Bus fährt rechts oder wendet im Bild")
				return
			wraps += 1
		previous = x
	check(wraps == 1, "test_left_loop: links hinaus und rechts hinein")
	check(Line1.service(75).position == Line1.OFFICE and Line1.service(90).position == Line1.MARKET,
			"test_left_loop: Fahrplan")
	var day := CityDay.new()
	day.reset(42)
	day.advance_minutes(70)
	var frame := CityFrame.new().build(day,0.0)
	check(day.members.bus.size() == 5 and not frame.visible_ids.has(1), "test_left_loop: Fahrt außerhalb des Tischs")
	var row := DayReport.sample(day,frame)
	check(row.bus == 5 and row.get("drawn_bus_riders",-1) == 0, "test_left_loop: tatsächliche und sichtbare Fahrgäste vermischt")
	check(row.get("vehicles",-1) == day.cars.size() and row.get("drawn_vehicles",-1) == frame.cars.size(), "test_left_loop: getrennte Autozahlen")

func test_controls() -> void:
	var main = traffic_scene()
	root.add_child(main)
	main.set_process(false)
	main.advance_time(29.625)
	main.get_node("%Pause").pressed.emit()
	var held = main.day.snapshot()
	var image = main.get_node("Table").street.state
	main.advance_time(4.0)
	check(main.day.snapshot() == held and image == main.get_node("Table").street.state, "test_controls: Pause läuft")
	check(held.minute == 59 and is_equal_approx(main.fraction,0.25), "test_controls: Zeitrest")
	main.get_node("%Double").pressed.emit()
	main.advance_time(1.5)
	check(main.day.minute == 65 and main.day.queues.market == [7], "test_controls: 2×")
	check("voll" in main.get_node("Ticker/Strip").headline, "test_controls: voller Bus")
	main.advance_time(2.5)
	check("voll" not in main.get_node("Ticker/Strip").headline, "test_controls: veraltete Meldung am nächsten Halt")
	main.advance_time(3.75)
	check(main.day.seats.has(7), "test_controls: zweiter Bus")
	main.get_node("%Reset").pressed.emit()
	check(main.day.minute == 0 and main.fraction == 0, "test_controls: Neustart")
	main.get_node("%Double").pressed.emit()
	main.advance_time(360)
	check(main.day.minute == 1440 and main.get_node("%Double").disabled, "test_controls: Tagesende")
	main.get_node("%Reset").pressed.emit()
	check(not main.get_node("%Double").disabled, "test_controls: Neustart ohne Geschwindigkeitswahl")
	main.free()

func test_targets() -> void:
	var main = traffic_scene()
	root.add_child(main)
	main.set_process(false)
	var table = main.get_node("Table")
	if not table.has_method("target_at"):
		check(false, "test_targets: Klickflächen fehlen")
	else:
		main.advance_time(30)
		var unit: Vector2 = table.size / Vector2(1536,1024)
		check(table.target_at(Vector2(446,785)*unit) == &"bus", "test_targets: Fahrzeug")
		check(table.target_at(Vector2(380,655)*unit) == &"stop", "test_targets: Dach")
		for y in [734,735,736]:
			var expected := &"stop" if y < 735 else &"bus"
			check(table.target_at(Vector2(380,y)*unit) == expected, "test_targets: Kante %d" % y)
		check(table.target_at(Vector2(760,813)*unit) == &"", "test_targets: Straße")
		check(table.target_at(Vector2(1240,520)*unit) == &"office", "test_targets: Büro")
		main.advance_time(7.5)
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
	var main = traffic_scene()
	root.add_child(main)
	main.set_process(false)
	var nav = main.get_node_or_null("Table/Navigation")
	if nav == null:
		check(false, "test_navigation: Navigation fehlt")
		main.free()
		return
	await process_frame
	main.advance_time(33.5) # 07:07, before the bus leaves the board.
	var table = main.get_node("Table")
	var unit: Vector2 = table.size / Vector2(1536,1024)
	var point: Vector2 = table.street.state.bus_position - Vector2(0,59)
	click_at(point*unit)
	click_at(point*unit)
	nav.open_detail(&"office")
	await create_timer(0.7).timeout
	check(nav.active == &"bus" and not nav.moving, "test_navigation: Doppelklick")
	check(nav.get_child_count() == 1, "test_navigation: gestapelte Ansichten")
	click_at(Vector2(1240,520)*unit)
	check(nav.active == &"bus", "test_navigation: Klick trifft die Stadt im Hintergrund")
	nav.back_to_table()
	await create_timer(0.7).timeout
	check(nav.active == &"" and not nav.moving and nav.get_child_count() == 0, "test_navigation: zurück")
	main.free()

func test_view_independence() -> void:
	var plain = traffic_scene()
	var touring = traffic_scene()
	for game in [plain,touring]:
		root.add_child(game)
		game.set_process(false)
	var nav = touring.get_node("Table/Navigation")
	var visits := {53:&"stop",67:&"bus",81:&"office"}
	for t in range(1,111):
		plain.advance_time(0.5)
		touring.advance_time(0.5)
		if visits.has(t):
			nav.open_detail(visits[t])
			await create_timer(0.6).timeout
			check(nav.active == visits[t] and not nav.moving, "test_view_independence: Ort %d" % t)
		var reference: Dictionary = plain.day.state()
		var frame: Dictionary = touring.get_node("Table").street.state
		check(frame.counts.office == reference.members.office.size(), "test_view_independence: Büro")
		check(frame.seats == reference.seats and frame.counts.stop == reference.queues.market.size(), "test_view_independence: Fahrt")
		check(frame.counts.home + frame.counts.out + frame.counts.away == 2500, "test_view_independence: Summe")
		if nav.detail:
			check(nav.detail.state == frame, "test_view_independence: Anzeige %d" % t)
		if t in [65,77,110]:
			nav.back_to_table()
			await create_timer(0.6).timeout
			check(nav.active == &"" and not nav.moving, "test_view_independence: Rückkehr %d" % t)
		check(touring.day.state() == reference, "test_view_independence: Abweichung bei %d" % t)
	plain.free()
	touring.free()

func test_paused_navigation() -> void:
	var main = traffic_scene()
	root.add_child(main)
	main.set_process(false)
	main.advance_time(48.125)
	var nav = main.get_node("Table/Navigation")
	var before: Dictionary = main.day.snapshot()
	click_at(Vector2(1056,556))
	main.set_process(true)
	nav.open_detail(&"bus")
	await create_timer(0.6).timeout
	check(nav.active == &"bus" and not nav.moving, "test_paused_navigation: Hinfahrt hängt")
	check(main.day.snapshot() == before, "test_paused_navigation: Zeit im Bus verstrichen")
	click_at(Vector2(107,38))
	await create_timer(0.6).timeout
	main.set_process(false)
	check(nav.active == &"" and not nav.moving, "test_paused_navigation: Rückweg hängt")
	check(main.day.snapshot() == before, "test_paused_navigation: Fahrt bei Pause verändert")
	click_at(Vector2(1140,556))
	main.advance_time(7.0)
	check(main.day.snapshot().places[7] == "office", "test_paused_navigation: Fortsetzen")
	main.free()

func test_restart() -> void:
	var main = traffic_scene()
	root.add_child(main)
	main.set_process(false)
	var initial: Dictionary = main.day.snapshot()
	var nav = main.get_node("Table/Navigation")
	var world = main.get_node("Table/World")
	var original: Transform2D = world.transform
	for phase in ["office","opening","returning"]:
		main.advance_time(720)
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
		check(main.day.snapshot() == initial and main.speed == 1, "test_restart: Uhr " + phase)
	main.free()

func test_stationary_pointer() -> void:
	# SubViewport remembers the synthetic pointer even when the OS mouse is elsewhere.
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280,720)
	root.add_child(viewport)
	var main = traffic_scene()
	viewport.add_child(main)
	main.set_process(false)
	main.advance_time(720)
	var table = main.get_node("Table")
	var nav = table.get_node("Navigation")
	nav.open_detail(&"bus")
	await create_timer(0.55).timeout
	nav.back_to_table()
	await create_timer(0.15).timeout
	var event := InputEventMouseMotion.new()
	event.position = Vector2(796,345)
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
	# Both reach the stop at 07:04, just before the doors close.
	day.reset(42,{9:commuter(56),3:commuter(56)})
	day.advance_minutes(65)
	check(day.seats == [3,9,0,0,0] and day.queues.market.is_empty(), "test_full_bus: letzter Einstieg um 07:04")
	day.reset(42)
	day.advance_minutes(620)
	check(day.members.bus.size() == 5 and day.queues.office.is_empty(), "test_full_bus: freier Platz um 16:20")

func test_cars() -> void:
	var main = traffic_scene()
	root.add_child(main)
	main.set_process(false)
	var day = main.day
	check(main.get_node_or_null("Table/World/UpperRoad") != null, "test_cars: obere Straße und Tiefgaragen fehlen")
	var group := {}
	for t in range(1,241):
		main.advance_time(0.5)
		for car in day.cars.values():
			if car.ids.size() == 3:
				group = car.duplicate(true)
				break
		if not group.is_empty():
			break
	check(not group.is_empty(), "test_cars: keine Fahrgemeinschaft zur Arbeit")
	main.get_node("%Pause").pressed.emit()
	main.get_node("%Solo").pressed.emit()
	check(day.car_limit == 1 and main.get_node("%Solo").button_pressed, "test_cars: Einzelbelegung")
	if not group.is_empty():
		check(day.cars[group.ids[0]] == group, "test_cars: laufende Fahrt verändert")
	var cut: int = day.minute
	var held: Dictionary = day.snapshot()
	main.advance_time(15)
	check(day.snapshot() == held, "test_cars: Pause")
	var starts := 0
	var east := false
	var west := false
	for t in range(cut+1,1441):
		day.advance_minutes(1)
		for car in day.cars.values():
			if car.start == t:
				check(car.ids.size() == 1, "test_cars: Mitfahrer trotz Beschränkung")
				starts += 1
				east = east or car.eastbound
				west = west or not car.eastbound
	check(starts > 0 and east and west, "test_cars: Gegenverkehr")
	check(day.members.car.is_empty() and day.members.garage_west.is_empty() and day.members.garage_east.is_empty(), "test_cars: Heimwege")
	main.get_node("%Reset").pressed.emit()
	check(day.car_limit == 3 and day.cars.is_empty() and main.get_node("%Shared").button_pressed, "test_cars: Neustart")
	main.advance_time(45)
	var normal: int = day.cars.size()
	main.get_node("%Reset").pressed.emit()
	main.get_node("%Solo").pressed.emit()
	main.advance_time(45)
	check(day.cars.size() > normal and day.cars.size() == day.members.car.size(), "test_cars: mehr Autos bei Einzelbelegung")
	main.get_node("%Shared").pressed.emit()
	main.advance_time(14)
	check(day.members.car.size() > day.cars.size(), "test_cars: Fahrgemeinschaft nach Lockerung")
	main.free()

func test_stable_places() -> void:
	var day := CityDay.new()
	var projection := CityFrame.new()
	var roster := {}
	for id in range(1,15):
		var plan := [Population.leg(1,&"office"),Population.leg(49+id,&"home_0001")]
		roster[id] = {"home":&"home_0001","role":&"work","plan":plan}
	day.reset(42,roster)
	day.advance_minutes(49)
	var before := projection.build(day,0.0)
	check(before.office.size() == 12 and before.office.has(7), "test_stable_places: volle Ansicht mit Tasche")
	day.advance_minutes(1)
	var after := projection.build(day,0.0)
	check(after.office.find(2) == before.office.find(2) and after.still[2].pos == before.still[2].pos,
			"test_stable_places: Sitznachbar wechselt beim Weggang von 1")
	check(not after.office.has(1) and after.office.has(13) and before.office.has(1), "test_stable_places: Platz nachbesetzen")
	day.advance_minutes(3)
	var sparse := projection.build(day,0.0)
	check(sparse.still[5].pos == before.still[5].pos and not sparse.still.has(0), "test_stable_places: Lücken behalten")
	var doubled := after.duplicate(true)
	doubled.figures.append(doubled.figures[0])
	check(not drawn_once(doubled), "test_stable_places: doppelt gezeichnete ID übersehen")

func drawn_once(frame: Dictionary) -> bool:
	var drawn := []
	for car in frame.get("cars",[]):
		drawn.append_array(car.ids)
	for item in frame.figures:
		drawn.append(item.id)
	for line in frame.queues.values():
		drawn.append_array(line.slice(0,9))
	for i in frame.seats.size():
		var x: float = frame.bus_position.x - Line1.SCALE*Line1.seat_x(i)
		if frame.seats[i] and x >= Line1.LEFT and x < Line1.RIGHT:
			drawn.append(frame.seats[i])
	var seen := {}
	for id in drawn:
		if seen.has(id) or not frame.sources.has(id):
			return false
		seen[id] = true
	return seen.size() == frame.sources.size()

func test_detail_motion() -> void:
	if not ResourceLoader.exists("res://views/activity.gd"):
		check(false, "test_detail_motion: Alltagsszenen fehlen")
		return
	var motion = load("res://views/activity.gd")
	var main = traffic_scene()
	root.add_child(main)
	main.set_process(false)
	main.advance_time(30.025)
	var frame: Dictionary = main.get_node("Table").street.state
	var start: Array = motion.queue(frame)
	var boarding: Dictionary = motion.passenger(frame,0)
	check(boarding.pos.x <= 206, "test_detail_motion: Einstieg vom Türrahmen verdeckt")
	check(frame.boarded.has(1) and not frame.queues.market.has(1), "test_detail_motion: Einstieg")
	main.advance_time(0.42)
	frame = main.get_node("Table").street.state
	var later: Array = motion.queue(frame)
	check(start[0].id == later[0].id and start[0].pos.x > later[0].pos.x, "test_detail_motion: Wartende rücken vor")
	check(motion.passenger(frame,0).pos != boarding.pos and frame.seats[0] == 1, "test_detail_motion: Weg zum Sitz")
	main.advance_time(24.555)
	var nav = main.get_node("Table/Navigation")
	nav.open_detail(&"office")
	nav.transition.custom_step(1.0)
	var held: Dictionary = main.day.snapshot()
	var scenes := {}
	var sizes := {}
	var previous := {}
	var walking := false
	for tick in 96:
		var current: Dictionary = main.get_node("Table").street.state
		var actors: Array = motion.office(current)
		check(nav.detail.occupants == actors, "test_detail_motion: Bürobild zeigt andere Personen")
		var ids := []
		for actor in actors:
			check(not ids.has(actor.id) and current.office.has(actor.id) and actor.id != 0, "test_detail_motion: Büro-ID")
			ids.append(actor.id)
			scenes[actor.pose] = true
			if previous.has(actor.id) and previous[actor.id].distance_to(actor.pos) > 1:
				walking = true
			previous[actor.id] = actor.pos
		sizes[actors.size()] = true
		check(ids.has(7), "test_detail_motion: Tasche im Büro")
		if tick == 0:
			main.get_node("%Pause").pressed.emit()
			main.advance_time(1.0)
			check(motion.office(main.get_node("Table").street.state) == actors and main.day.snapshot() == held, "test_detail_motion: Pause")
			main.get_node("%Normal").pressed.emit()
		main.advance_time(0.125)
	check(sizes.size() > 1 and walking and scenes.has(&"typing") and scenes.has(&"talk"), "test_detail_motion: Büroalltag")
	main.advance_time(720)
	check(motion.office(main.get_node("Table").street.state).is_empty(), "test_detail_motion: leeres Büro")
	check(nav.detail.occupants.is_empty(), "test_detail_motion: leere Detailansicht")
	main.free()

func test_day_rollover() -> void:
	var day := CityDay.new()
	day.reset(42,{7:{"home":&"home_0001","role":&"local","plan":[Population.leg(1078,&"cafe")]}})
	day.advance_minutes(1080)
	check(day.minute == 1080 and day.places[7] == &"walk", "test_day_rollover: Mitternacht")
	check(CityFrame.clock_text(day.minute) == "00:00", "test_day_rollover: Uhr")
	day.advance_minutes(3)
	check(day.places[7] == &"cafe", "test_day_rollover: Ankunft um 00:03")

func test_full_day() -> void:
	if not ResourceLoader.exists("res://tests/day_report.gd"):
		check(false, "test_full_day: Tagesprotokoll fehlt")
		return
	var report = load("res://tests/day_report.gd").new()
	var day := CityDay.new()
	var projection := CityFrame.new()
	var expected := range(1,2501)
	day.reset(42)
	var samples := []
	var hits := 0
	var longest_queue := 0
	for t in range(1441):
		var state := day.state()
		var frame := projection.build(day,0.0)
		var sample: Dictionary = report.sample(day,frame)
		if t == 392:
			var jumped = traffic_scene()
			root.add_child(jumped)
			jumped.set_process(false)
			jumped.advance_time(t/2.0)
			var single: Dictionary = jumped.get_node("Table").street.state
			check(single.still == frame.still and single.office == frame.office, "test_full_day: Plätze nach Zeitsprung")
			jumped.free()
		if t == 390:
			check(frame.still.has(7) and frame.still[7].site == &"cafe", "test_full_day: Tasche im Café")
			check(not Rect2(272,626,202,109).has_point(frame.still[7].pos), "test_full_day: Tasche hinter Haltestelle")
		check_population(state,expected)
		check_transit(state)
		var drivers := []
		for car in state.cars.values():
			drivers.append_array(car.ids)
			check(car.ids.size() >= 1 and car.ids.size() <= 3,"test_full_day: Sitze im Auto")
		var members: Array = state.members.car.duplicate()
		members.sort()
		drivers.sort()
		check(drivers == members,"test_full_day: Personen im Auto bei %s" % t)
		longest_queue = maxi(longest_queue,maxi(state.members.garage_west.size(),state.members.garage_east.size()))
		var transit := members.size()
		for place in [&"walk",&"bus",&"stop_market",&"stop_office",&"garage_east",&"garage_west"]:
			transit += state.members[place].size()
		check(frame.counts.out == transit, "test_full_day: Verkehr")
		check(frame.counts.home+frame.counts.out+frame.counts.away == 2500, "test_full_day: Summe")
		check(drawn_once(frame), "test_full_day: doppelte Darstellung bei %d" % t)
		for id in frame.visible_ids:
			if day.places.get(id) != frame.sources[id]:
				check(false,"test_full_day: falsche Darstellung %d bei %d" % [id,t])
				return
		check(frame.visible_ids.size() == sample.visible, "test_full_day: sichtbar")
		if Line1.service(t).departure and day.seats.has(0):
			check(day.queues[Line1.service(t).stop].is_empty(), "test_full_day: trotz Platz zurückgeblieben bei %d" % t)
		if t in [90,240,390,690,1020]:
			print(frame.time, " sichtbar ",sample.visible)
		if t >= 60 and t < 780 and t%15 == 0 and sample.visible >= 120 and sample.visible <= 180:
			hits += 1
		samples.append(sample)
		if t != 1440:
			day.advance_minutes(1)
	print("Tagesstichproben 120–180: %d/48" % hits)
	check(longest_queue < 20, "test_full_day: überfüllte Tiefgarage im Normalbetrieb (%d)" % longest_queue)
	for t in [90,240,390,690,1020]:
		var target: Array = {90:[160,220],240:[80,120],390:[140,180],690:[100,150],1020:[10,30]}[t]
		check(samples[t].visible >= target[0] and samples[t].visible <= target[1], "test_full_day: Verkehr um %s" % samples[t].clock)
	var end := day.snapshot()
	day.advance_minutes(1)
	check(day.minute == 1440 and day.snapshot() == end, "test_full_day: Tagesende")
	check(samples.size() == 1441 and report.save(samples) == OK, "test_full_day: Tagesprotokoll")
	day.reset(42)
	check(report.sample(day,projection.build(day,0.0)) == samples[0], "test_full_day: Neustart")

func test_morning_replay() -> void:
	await compare_morning(false,false)

func compare_morning(with_cases: bool, solo: bool) -> void:
	var path := "res://tests/fixtures/morning.json"
	if not FileAccess.file_exists(path):
		check(false, "test_morning_replay: Vergleichslauf fehlt")
		return
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var games := []
	var completed := [0,0,0,0]
	var states := []
	for i in 4:
		var main = load("res://main.tscn").instantiate() if with_cases else traffic_scene()
		root.add_child(main)
		main.set_process(false)
		main.day.reset(int(spec.seed),{},main.initial_health)
		if with_cases and main.day.stats.sick != 1:
			check(false,"test_health_replay: Startfall beim Zurücksetzen verloren")
			main.free()
			return
		main.get_node("%Double" if i >= 2 else "%Normal").pressed.emit()
		main.advance_time(spec.start/(2*main.speed))
		games.append(main)
	var action_index := 0
	for minute in range(int(spec.start),int(spec.end)+1):
		for i in games.size():
			var game = games[i]
			if minute > spec.start:
				game.advance_time(0.25)
				if i < 2:
					game.advance_time(0.25)
			check(game.day.minute == minute, "test_morning_replay: Zeit")
			if solo and minute == 75:
				game.get_node("%Solo").pressed.emit()
			if i % 2 == 1 and action_index < spec.switches.size() and spec.switches[action_index][0] == minute:
				var nav = game.get_node("Table/Navigation")
				var place := StringName(spec.switches[action_index][1])
				if place == &"":
					nav.back_to_table()
				else:
					nav.open_detail(place)
				if nav.moving:
					nav.transition.custom_step(1.0)
					if not nav.moving and nav.active == place:
						completed[i] += 1
			if i > 0 and game.day.state() != games[0].day.state():
				var culprit := 0
				for id in game.day.people:
					if game.day.health.phase[id] != games[0].day.health.phase[id] or game.day.places[id] != games[0].day.places[id]:
						culprit = id
						break
				check(false,"test_morning_replay: Minute %d, Lauf %d, ID %s, Ansicht %s" % [minute,i,culprit,game.get_node("Table/Navigation").active])
		states.append(minute)
		if action_index < spec.switches.size() and spec.switches[action_index][0] == minute:
			action_index += 1
			await process_frame
	check(states.size() == 151, "test_morning_replay: Minuten 30 bis 180")
	check(completed == [0,12,0,12], "test_morning_replay: Ansichten %s" % [completed])
	print("Morgen ",states.size()," Stände, Fälle ",with_cases,", Solo ",solo,", Wechsel ",completed)
	for game in games:
		game.free()

func test_reference_counts() -> void:
	var path := "res://tests/fixtures/health_cases.gd"
	if not ResourceLoader.exists(path):
		check(false, "test_reference_counts: Startstände fehlen")
		return
	var cases = load(path)
	for key in [&"counts",&"hidden",&"clear"]:
		var main = load("res://main.tscn").instantiate()
		main.initial_health = cases.initial(key)
		root.add_child(main)
		main.set_process(false)
		main.get_node("%Pause").pressed.emit()
		var nav = main.get_node("Table/Navigation")
		nav.open_detail(&"office")
		nav.transition.custom_step(1.0)
		var frame: Dictionary = nav.detail.state
		var day: CityDay = main.day
		var panel = main.get_node("Sidebar/PanelArt")
		check(day.minute == 0 and frame.counts.office == 0 and frame.local_sick.office == 0,"test_reference_counts: leeres Büro")
		check(day.stats.is_active() == (key != &"clear"),"test_reference_counts: aktiv %s" % key)
		if key == &"counts":
			check(frame.health == {"quiet":2284,"sick":146,"recovered":62,"dead":8},"test_reference_counts: Stadt")
			check(panel.state.curve[-1] == 146 and day.stats.ever_sick == 216 and day.stats.exposed_curve[0] == 14,"test_reference_counts: Kurve und Bilanz")
			check(day.members.inactive.size() == 8 and frame.counts.home == 2492,"test_reference_counts: Todesfälle")
		elif key == &"hidden":
			check(frame.health.quiet == 2500 and day.stats.ever_sick == 0 and frame.curve[-1] == 0,"test_reference_counts: blau")
			main.get_node("%Normal").pressed.emit()
			main.advance_time(10)
			check(panel.state.curve[19] == 0 and panel.state.curve[20] == 1 and day.stats.ever_sick == 1,"test_reference_counts: neuer Fall")
		else:
			check(day.stats.ever_sick == 1 and frame.health.recovered == 1 and frame.curve[-1] == 0,"test_reference_counts: Ende")
		main.free()

func test_health_replay() -> void:
	if not ResourceLoader.exists("res://tests/second_bus.gd"):
		check(false, "test_health_replay: wiederholbare zweite Busfahrt fehlt")
		return
	await compare_morning(true,false)
	await compare_morning(true,true)
	var main = load("res://tests/second_bus.gd").add_game(root)
	main.set_process(false)
	check(main.day.minute == 85 and main.speed == 0,"test_health_replay: Testfahrt um 07:25 in Pause")
	main.get_node("%Normal").pressed.emit()
	main.advance_time(2.5)
	var nav = main.get_node("Table/Navigation")
	nav.open_detail(&"office")
	main.get_node("%Pause").pressed.emit()
	var snapshot: Dictionary = main.day.snapshot()
	nav.transition.custom_step(1.0)
	main.advance_time(10)
	check(main.day.snapshot() == snapshot and nav.active == &"office","test_health_replay: Pause während Zoom")
	main.get_node("%Double").pressed.emit()
	main.advance_time(2.5)
	check(main.day.health.phase[7] == &"E" and nav.detail.state.health.sick == 1,"test_health_replay: Fahrt außerhalb des Bilds")
	main.advance_time(5)
	check(nav.detail.state.local_sick.office == 2 and main.day.stats.ever_sick == 2,"test_health_replay: Büro")
	main.get_node("%Reset").pressed.emit()
	check(main.day.minute == 0 and main.day.stats.sick_curve.size() == 1 and main.day.stats.exposed_curve.size() == 1 and not nav.visible,"test_health_replay: Neustart")
	main.free()

func test_health_day() -> void:
	var day := CityDay.new()
	day.reset(42,{},{6:&"I"})
	var expected := range(1,2501)
	var projection := CityFrame.new()
	var seen := {}
	var peak := 0
	var bag_red_in_office := false
	for minute in range(1441):
		var frame := projection.build(day,0.0)
		var state := day.state()
		check_population(state,expected)
		check_transit(state)
		var tally := {&"S":0,&"E":0,&"I":0,&"R":0,&"D":0}
		for id in expected:
			var code: StringName = day.health.phase[id]
			tally[code] += 1
			if code == &"I":
				seen[id] = true
			if (code == &"D") != (day.places[id] == &"inactive") or frame.status[id] != (&"S" if code == &"E" else code):
				check(false,"test_health_day: Minute %d, ID %d, Tisch" % [minute,id])
				return
		var h: Dictionary = frame.health
		var c: Dictionary = frame.counts
		if frame.focus == &"office" and frame.status[7] == &"I":
			bag_red_in_office = true
		check([h.quiet,h.sick,h.recovered,h.dead] == [tally.S+tally.E,tally.I,tally.R,tally.D],"test_health_day: Zähler %d" % minute)
		check(h.quiet+h.sick+h.recovered+h.dead == 2500 and c.home+c.out+c.away+c.inactive == 2500,"test_health_day: Summe %d" % minute)
		check(frame.curve.size() == minute+1 and frame.curve[-1] == tally.I and day.stats.exposed_curve[minute] == tally.E,"test_health_day: Kurven %d" % minute)
		check(day.stats.ever_sick == seen.size() and day.stats.is_active() == (tally.I+tally.E > 0),"test_health_day: Aktivität %d" % minute)
		var riders := []
		for car in day.cars.values():
			riders.append_array(car.ids)
		riders.sort()
		var seated: Array = day.members.car.duplicate()
		seated.sort()
		check(riders == seated,"test_health_day: Autos %d" % minute)
		peak = maxi(peak,h.sick)
		day.advance_minutes(1)
	check(peak > 1 and seen.size() > 1,"test_health_day: kein Folgefall beim normalen Start")
	check(bag_red_in_office,"test_health_day: ID 7 wird im normalen Büroablauf nie rot")
	var end := day.snapshot()
	day.advance_minutes(1)
	check(day.snapshot() == end,"test_health_day: Tagesende")
	day.reset(42,{},{6:&"I"})
	day.advance_minutes(1440)
	check(day.snapshot() == end,"test_health_day: Zeitsprung")
	print("M3 Tag 1441 Stände, Spitze ",peak,", jemals ",seen.size(),", Ende ",day.stats.public_counts())

func test_office_counts() -> void:
	var day := CityDay.new()
	day.health = load("res://tests/fixtures/first_case.gd").new()
	day.reset(42,{},{6:&"I"})
	var view := CityFrame.new()
	var frame := view.build(day,0)
	if not frame.has("local_sick"):
		check(false, "test_office_counts: Ortszähler fehlen")
		return
	var cases := {90:[1,0,0],91:[0,1,0],100:[0,1,0],105:[0,0,0],110:[0,0,1],120:[0,0,2]}
	for t in range(1,121):
		day.advance_minutes(1)
		view.sync_minute(day)
		if not cases.has(t):
			continue
		frame = view.build(day,0)
		var local: Dictionary = frame.local_sick
		check([local.stop,local.bus,local.office] == cases[t],"test_office_counts: Ort %d" % t)
		check(frame.health.sick == (2 if t == 120 else 1),"test_office_counts: Stadt %d" % t)
		if t == 110:
			var occupants := preload("res://views/activity.gd").office(frame)
			var ids := occupants.map(func(person): return person.id)
			check(frame.counts.office == 248 and ids.size() == 8,"test_office_counts: Belegung um 07:50")
			check(not ids.has(6) and ids.has(7) and frame.status[7] == &"S","test_office_counts: Bildausschnitt")
	check(frame.status[7] == &"I" and frame.curve[-1] == 2,"test_office_counts: Farbwechsel um 08:00")

func test_history() -> void:
	var day = load("res://city/city_day.gd").new()
	day.health = load("res://tests/fixtures/first_case.gd").new()
	day.health.fatal = [6]
	day.reset(42,{},{6:&"I"})
	if not "exposed_curve" in day.stats:
		check(false, "test_history: verborgener Verlauf fehlt")
		return
	check(day.stats.ever_sick == 1 and day.stats.is_active(),"test_history: Startfall")
	day.advance_minutes(110)
	var past: Dictionary = day.snapshot()
	check(day.stats.ever_sick == 1 and past.exposed_curve[100] == 1,"test_history: E bereits gezählt")
	day.advance_minutes(10)
	check(day.stats.ever_sick == 2 and day.stats.exposed_curve.size() == 121,"test_history: Summe 08:00")
	for minute in 121:
		check(day.stats.exposed_curve[minute] == (1 if minute >= 100 and minute < 120 else 0),"test_history: E bei %d" % minute)
	day.advance_minutes(180)
	check(day.stats.dead == 1 and day.stats.recovered == 1 and not day.stats.is_active(),"test_history: Ende")
	check(day.stats.ever_sick == 2 and past.ever_sick == 1 and past.exposed_curve.size() == 111 and past.sick_curve.size() == 111,"test_history: Rückblick verändert")
	var frame := CityFrame.new().build(day,0)
	check(not frame.has("exposed_curve") and not frame.health.has("exposed"),"test_history: E öffentlich")

func test_city_counters() -> void:
	var day := CityDay.new()
	var roster := {}
	for id in range(1,6):
		roster[id] = commuter(46)
	day.health = load("res://tests/fixtures/first_case.gd").new()
	day.reset(42,roster,{2:&"E",3:&"I",4:&"R",5:&"D"})
	var view := CityFrame.new()
	var start := view.build(day,0.0)
	if not start.has("health"):
		check(false, "test_city_counters: Stadtzahlen und Kurve fehlen")
		return
	check(start.health == {"quiet":2,"sick":1,"recovered":1,"dead":1},"test_city_counters: fünf IDs")
	check(start.status[1] == start.status[2] and start.status[1] != start.status[3],"test_city_counters: Farben")
	day.advance_minutes(1)
	check(view.build(day,0.5).health == start.health,"test_city_counters: unveränderte Minute")
	day.advance_minutes(19)
	var current := view.build(day,0.8)
	check(current.curve.size() == 21 and current.curve[19] == 1 and current.curve[20] == 2,"test_city_counters: Sprung")
	check(current.health.sick == 2 and start.curve.size() == 1 and start.status[1] == start.status[2],"test_city_counters: alter Stand")
	var main = load("res://main.tscn").instantiate()
	main.day.health = load("res://tests/fixtures/first_case.gd").new()
	root.add_child(main)
	main.set_process(false)
	var panel = main.get_node("Sidebar/PanelArt")
	var street = main.get_node("Table").street
	check(panel.state.health.sick == 1 and street.person_color(6) == panel.RED,"test_city_counters: erster Fall")
	main.advance_time(49.5)
	var before: Dictionary = panel.state.health
	main.advance_time(0.5)
	check(panel.state.health == before and panel.state.status[6] != panel.state.status[7],"test_city_counters: E verraten")
	main.advance_time(10)
	check(street.person_color(7) == panel.RED and panel.state.curve[-1] == 2,"test_city_counters: rote Tasche")
	main.get_node("%Reset").pressed.emit()
	check(panel.state.curve.size() == 1 and panel.state.health.sick == 1 and street.person_color(7) == panel.BLUE,"test_city_counters: Neustart")
	main.free()

func test_retire_in_transit() -> void:
	var day := CityDay.new()
	day.health = load("res://tests/fixtures/first_case.gd").new()
	day.reset(42,{},{7:&"D"})
	var first := CityFrame.new().build(day,0.0)
	check(first.focus == &"inactive" and first.counts.home == 2499,"test_retire_in_transit: D zu Hause gezählt")
	if not first.counts.has("inactive"):
		return
	var projection := CityFrame.new()
	for m in range(1441):
		var counts: Dictionary = projection.build(day,0.0).counts
		check(counts.home + counts.away + counts.out + counts.inactive == 2500 and counts.inactive == 1,"test_retire_in_transit: Bevölkerung %s" % m)
		day.advance_minutes(1)
	var cases := {46:&"home_0001",54:&"walk",60:&"stop_market",75:&"bus",111:&"office",135:&"stop_office"}
	for t in cases:
		day.reset(42,{7:commuter(46,111)},{7:&"I"})
		day.health.set("fatal",[7])
		day.health.due[7] = t
		day.advance_minutes(t-1)
		check(day.places[7] == cases[t],"test_retire_in_transit: Ausgangsort %d" % t)
		var view := CityFrame.new()
		view.sync_minute(day)
		day.advance_minutes(1)
		var frame := view.build(day,0.0)
		check(frame.focus == &"inactive" and frame.counts.inactive == 1 and not frame.visible_ids.has(7),"test_retire_in_transit: sichtbar %d" % t)
		check_transit(day.state())
		day.advance_minutes(CityDay.END)
		check_population(day.state(),[7])
		check(day.members.inactive == [7] and day.walks.is_empty(),"test_retire_in_transit: später aufgebrochen %d" % t)
	for test in [[8,1,3],[15,1,3],[15,2,3],[23,1,3],[15,1,1]]:
		var t: int = test[0]
		var victim: int = test[1]
		var roster := {}
		for id in range(1,test[2]+1):
			var leg := Population.leg(2,&"office")
			leg.garage = &"garage_west"
			roster[id] = {"home":&"home_0002","role":&"work","plan":[leg]}
		day.reset(42,roster,{victim:&"I"})
		day.health.set("fatal",[victim])
		day.health.due[victim] = t
		day.advance_minutes(t-1)
		check(day.places[victim] == (&"garage_west" if t == 8 else &"car"),"test_retire_in_transit: Start %s" % [test])
		var before := CityFrame.new().build(day,0.0)
		day.advance_minutes(1)
		var remaining := roster.keys()
		remaining.erase(victim)
		if t == 15 and not remaining.is_empty():
			var car: Dictionary = day.cars.get(remaining[0],{})
			check(car.get("ids") == remaining and car.start == 9 and car.eastbound,"test_retire_in_transit: Fahrerwechsel")
			var after := CityFrame.new().build(day,0.0)
			check(before.cars[0].ids == [1,2,3] and after.cars[0].ids == remaining,"test_retire_in_transit: alter Bildstand verändert")
			check(before.cars[0].get("style",-1) == after.cars[0].get("style",-2),"test_retire_in_transit: Fahrzeug wechselt sein Aussehen")
		elif t == 15:
			check(day.cars.is_empty(),"test_retire_in_transit: Geisterauto")
		day.advance_minutes(23-t)
		check(day.cars.is_empty() and day.members.walk == remaining,"test_retire_in_transit: Zielgarage um 06:23")
		day.advance_minutes(CityDay.END)
		check(day.members.office == remaining and day.members.inactive == [victim],"test_retire_in_transit: Mitfahrer verloren")
		check_population(day.state(),roster.keys())

func test_encounter_groups() -> void:
	if not ResourceLoader.exists("res://city/encounters.gd"):
		check(false, "test_encounter_groups: getrennte Fahrten fehlen")
		return
	var sites = load("res://city/encounters.gd")
	var day = CityDay.new()
	var roster := {}
	for id in range(1,21):
		roster[id] = commuter(46)
		if id > 17:
			roster[id].home = &"home_0002"
	day.reset(42,roster)
	for id in range(1,5):
		day._move(id,&"car")
	day.cars = {1:{"ids":[1,2]},3:{"ids":[3,4]}}
	for id in [5,6]:
		day._move(id,&"bus")
	day.seats = [5,0,6,0,0]
	for id in [7,8]:
		day._move(id,&"stop_market")
		day.queues.market.append(id)
	var groups: Array = sites.groups(day)
	var grouped := []
	for group in groups:
		grouped.append_array(group)
	grouped.sort()
	check(grouped == range(1,21),"test_encounter_groups: fehlende oder doppelte Zuordnung")
	for group in [[1,2],[3,4],[5,6],[7,8],[9,10,11,12,13,14,15,16,17],[18,19,20]]:
		check(groups.has(group),"test_encounter_groups: Gruppe %s" % [group])
	for id in range(1,18):
		day._move(id,&"office")
	day.cars.clear()
	day.seats.fill(0)
	day.queues.market.clear()
	day._move(1,&"walk")
	groups = sites.groups(day)
	check(groups.has([2,3,4,5,6,7,8]) and groups.has([9,10,11,12,13,14,15,16]), "test_encounter_groups: wechselnde Bürogruppe")
	var h = load("res://tests/fixtures/first_case.gd").new()
	h.reset(42,range(1,9),{6:&"I",1:&"E",2:&"R"})
	h.meet(100,[[1,7],[2,7],[6,4],[5,8]])
	check(h.phase[7] == &"S","test_encounter_groups: E oder R hat angesteckt")
	h.meet(100,[[6,7,2],[6,7,1]])
	check(h.phase[7] == &"E" and h.phase[2] == &"R" and h.phase[1] == &"E","test_encounter_groups: S erwartet")
	var original = load("res://city/outbreak.gd").new()
	var reversed = load("res://city/outbreak.gd").new()
	for health in [original,reversed]:
		health.reset(42,range(1,9),{6:&"I",4:&"I"})
	original.meet(1,[[6,1,3],[4,2,3]])
	reversed.meet(1,[[4,2],[6,3,1]])
	check(original.phase == reversed.phase and original.rng.state == reversed.rng.state,"test_encounter_groups: Reihenfolge oder doppelter Wurf")

func test_second_bus() -> void:
	var day = load("res://city/city_day.gd").new()
	if not "health" in day:
		check(false, "test_second_bus: keine Begegnungen im Hintergrund")
		return
	day.health = load("res://tests/fixtures/first_case.gd").new()
	day.reset(42,{},{6:&"I"})
	day.advance_minutes(89)
	var before: Dictionary = day.snapshot()
	day.advance_minutes(11)
	var frame := CityFrame.new().build(day,0.0)
	var row := DayReport.sample(day,frame)
	check(row.bus == 5 and row.drawn_bus_riders == 0,"test_second_bus: Fahrt am Tischrand")
	check(day.seats.has(6) and day.seats.has(7),"test_second_bus: gemeinsame Fahrt fehlt")
	check(day.health.phase[7] == &"E" and before.phase[7] == &"S","test_second_bus: Begegnung im Hintergrund fehlt")
	day.advance_minutes(10)
	var end: Dictionary = day.snapshot()
	day.reset(42,{},{6:&"I"})
	day.advance_minutes(89)
	day.advance_minutes(21)
	check(day.snapshot() == end,"test_second_bus: Sprung bis 07:50")
	day.reset(42,{},{6:&"I"})
	for minute in 110:
		day.advance_minutes(1)
	check(day.snapshot() == end,"test_second_bus: Einzelschritte")
	var roster := Population.generate(42)
	roster[6].plan[0].at = 101
	day.reset(42,roster,{6:&"I"})
	day.advance_minutes(110)
	check(day.health.phase[7] == &"S","test_second_bus: Ansteckung ohne gemeinsame Fahrt")
	day.reset(42)
	day.advance_minutes(110)
	check(day.health.phase.values().count(&"S") == 2500,"test_second_bus: Vergleich ohne ersten Fall")

func test_health_phases() -> void:
	if not ResourceLoader.exists("res://city/outbreak.gd"):
		check(false, "test_health_phases: Gesundheitszustände fehlen")
		return
	var health = load("res://tests/fixtures/first_case.gd").new()
	health.fatal = [6]
	health.reset(42,[6,7,9],{6:&"I",7:&"E"})
	check(health.phase == {6:&"I",7:&"E",9:&"S"}, "test_health_phases: Start")
	health.advance_due(19)
	check(health.phase[7] == &"E", "test_health_phases: zu früh sichtbar")
	health.advance_due(20)
	check(health.phase[7] == &"I", "test_health_phases: Wechsel fehlt")
	check(health.advance_due(179).is_empty() and health.phase[6] == &"I","test_health_phases: vorzeitig beendet")
	check(health.advance_due(180) == [6] and health.phase[6] == &"D","test_health_phases: Todesfall fehlt")
	check(health.advance_due(181).is_empty(), "test_health_phases: doppelt")
	health.advance_due(199)
	check(health.phase[7] == &"I","test_health_phases: verkürzte Dauer")
	health.advance_due(200)
	health.advance_due(500)
	check(health.phase == {6:&"D",7:&"R",9:&"S"} and health.due.is_empty(), "test_health_phases: Endzustand")
	health.reset(42,[7],{7:&"E"})
	health.reset(42,[6,7])
	health.advance_due(20)
	check(health.phase == {6:&"S",7:&"S"} and health.due.is_empty(), "test_health_phases: Neustart")
