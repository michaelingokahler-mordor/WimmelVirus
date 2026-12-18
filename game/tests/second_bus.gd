extends SceneTree
## Interactive M3 test. Only the outcome of an eligible encounter is fixed.

func _initialize() -> void:
	start.call_deferred()

static func add_game(viewport: Window):
	var game = load("res://main.tscn").instantiate()
	game.day.health = preload("res://tests/fixtures/first_case.gd").new()
	viewport.add_child(game)
	game.advance_time(42.5)
	game.get_node("%Pause").pressed.emit()
	return game

func start() -> void:
	root.title = "Wimmelvirus · Testfahrt · Linie 1"
	add_game(root)
