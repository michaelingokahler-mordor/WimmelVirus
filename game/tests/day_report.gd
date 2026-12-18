class_name DayReport
extends RefCounted

static func sample(day: CityDay, frame: Dictionary) -> Dictionary:
	var row := {"minute":day.minute,"clock":frame.time,"population":day.places.size(),
		"home":frame.counts.home,"out":frame.counts.out,"away":frame.counts.away}
	for site in CityDay.SITES:
		row[site] = day.members[site].size()
	row.vehicles = day.cars.size()
	row.drawn_vehicles = frame.cars.size()
	row.drawn_bus_riders = 0
	for id in frame.seats:
		if id and frame.sources.get(id) == &"bus":
			row.drawn_bus_riders += 1
	row.visible = frame.visible_ids.size()
	row.ids = " ".join(frame.visible_ids)
	return row

static func save(samples: Array) -> Error:
	var folder := ProjectSettings.globalize_path("res://../build")
	var error := DirAccess.make_dir_recursive_absolute(folder)
	if error != OK:
		return error
	var file := FileAccess.open(folder.path_join("m2-tag.csv"),FileAccess.WRITE)
	if not file:
		return FileAccess.get_open_error()
	file.store_csv_line(PackedStringArray(samples[0].keys()))
	for row in samples:
		file.store_csv_line(PackedStringArray(row.values().map(str)))
	file.flush()
	return file.get_error()
