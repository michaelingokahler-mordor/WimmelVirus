extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	await test_layout()
	for failure in failures:
		printerr("FAIL ", failure)
	if failures.is_empty():
		print("M1 OK")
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
