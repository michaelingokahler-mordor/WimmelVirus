extends SceneTree
## Rendered, wall-clock benchmark. State comparisons run in tests/run.gd
## so that copying the day never distorts the intervals measured here.

const INPUT := "res://tests/fixtures/morning.json"
const DIR := "res://../build/m3-morgen/"
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(INPUT))
	Engine.max_fps = 60
	var folder := ProjectSettings.globalize_path(DIR)
	DirAccess.make_dir_recursive_absolute(folder)
	var result := {"cpu":OS.get_processor_name(),"gpu":RenderingServer.get_video_adapter_name(),
		"system":OS.get_name(),"version":OS.get_version(),"engine":Engine.get_version_info().string,
		"size":str(root.size),"limit":Engine.max_fps,"vsync":DisplayServer.window_get_vsync_mode(),
		"seed":spec.seed,"runs":[]}
	if root.size != Vector2i(int(spec.width),int(spec.height)):
		printerr("Falsche Auflösung ",root.size)
		quit(1)
		return
	for speed in [1,2]:
		for tour in [false,true]:
			var data := await measure(spec,speed,tour,folder)
			result.runs.append(data)
			print(JSON.stringify(data))
	var summary := FileAccess.open(folder.path_join("m3-morgen.json"),FileAccess.WRITE)
	if not summary:
		quit(1)
		return
	result.failures = failures
	summary.store_string(JSON.stringify(result,"  "))
	summary.close()
	for issue in failures:
		printerr(issue)
	quit(0 if failures.is_empty() else 1)

func measure(spec: Dictionary, speed: int, tour: bool, folder: String) -> Dictionary:
	# Only the replay may change time and camera during a measured run.
	root.gui_disable_input = true
	root.title = "Wimmelvirus · Automatische Messung · %d× %s" % [speed, "mit Zoom" if tour else "Übersicht"]
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var nav = game.get_node("Table/Navigation")
	game.day.reset(int(spec.seed),{},game.initial_health)
	if game.day.stats.sick != 1:
		failures.append("Der erste Fall fehlt am Morgen")
	game.get_node("%Double" if speed == 2 else "%Normal").pressed.emit()
	game.advance_time((spec.start-6)/(speed*2.0))
	var label := "%dx-%s" % [speed, "zoom" if tour else "stadt"]
	var events: Array = spec.switches if tour else []
	var index := 0
	var completed := 0
	var rows := []
	var gaps := PackedFloat64Array()
	var transitions := {}
	var active := ""
	var previous := 0
	var worst := []
	var unexpected_input := false
	print("START ",label)
	while game.day.minute < int(spec.start):
		await RenderingServer.frame_post_draw
	previous = Time.get_ticks_usec()
	while game.day.minute < int(spec.end):
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		var gap := (now-previous)/1000.0
		previous = now
		var minute: int = game.day.minute
		var spot: String = nav.active if not nav.active.is_empty() else "table"
		if not unexpected_input and (game.speed != speed or (not tour and spot != "table")):
			failures.append(label+" unerwartetes Tempo oder Ansicht bei Minute "+str(minute))
			unexpected_input = true
		var row := [rows.size()+1,minute,spot,active,gap]
		rows.append(row)
		gaps.append(gap)
		if worst.is_empty() or gap > worst[4]:
			worst = row
		if not active.is_empty():
			transitions[active] = maxf(transitions.get(active,0.0),gap)
			if not nav.moving:
				if String(nav.active) == events[index-1][1]:
					completed += 1
				else:
					failures.append(label+" falsches Ziel "+active)
				active = ""
		while index < events.size() and minute >= events[index][0]:
			var action: Array = events[index]
			index += 1
			if nav.moving:
				failures.append(label+" blockiert bei "+str(action))
				continue
			var target := StringName(action[1])
			active = "%03d-%s" % [int(action[0]),"table" if target.is_empty() else String(target)]
			if target.is_empty():
				nav.back_to_table()
			else:
				nav.open_detail(target)
			if not nav.moving:
				failures.append(label+" ausgelassen "+active)
	if completed != events.size():
		failures.append(label+" unvollständige Übergänge")
	game.queue_free()
	await process_frame
	var file := FileAccess.open(folder.path_join("m3-"+label+".csv"),FileAccess.WRITE)
	if file:
		file.store_csv_line(["frame","minute","view","transition","ms"])
		for row in rows:
			file.store_csv_line(PackedStringArray(row.map(str)))
		file.close()
	else:
		failures.append(label+" Schreibfehler")
	gaps.sort()
	var count := gaps.size()
	return {"name":label,"frames":count,"switches":completed,"median_ms":gaps[ceili(0.5*count)-1],
		"p95_ms":gaps[ceili(0.95*count)-1],"worst":worst,"transitions":transitions}
