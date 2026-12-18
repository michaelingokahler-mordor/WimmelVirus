extends RefCounted
## A short, repeatable timetable. All views read the same positions and IDs.

const END := 30.0
const ARRIVAL := 5.0
const DEPARTURE := 15.0
const DESTINATION := 24.0
const EXIT := 25.0
const BOARD := {3: 7.0, 7: 10.0, 4: 12.5}
const START_X := 183.0
const MARKET_X := 446.0
const OFFICE_X := 1125.0

var elapsed := 0.0

func advance(seconds: float) -> void:
	elapsed = minf(END, elapsed + maxf(0, seconds))

func reset() -> void:
	elapsed = 0.0

func snapshot() -> Dictionary:
	var places := {1: "bus", 2: "bus", 5: "office", 6: "office"}
	var queue := {}
	var order := BOARD.keys()
	for index in order.size():
		var id: int = order[index]
		if elapsed >= BOARD[id]:
			places[id] = "bus"
			continue
		places[id] = "stop"
		# Each person leaves a gap for the next person to step into.
		var x := 465.0 - 65.0 * index
		var boards_at: float = BOARD[id]
		for previous in BOARD.values():
			if previous < boards_at:
				x += 65.0 * smoothstep(previous, previous + 1.0, elapsed)
		x += 70.0 * smoothstep(boards_at - 1.2, boards_at, elapsed)
		queue[id] = Vector2(x, 736)
	if elapsed >= EXIT:
		places[7] = "office" if elapsed >= END else "walk"
	var bus_x := lerpf(START_X, MARKET_X, 1.0 - pow(1.0 - minf(1, elapsed / ARRIVAL), 2))
	bus_x += (OFFICE_X - MARKET_X) * smoothstep(DEPARTURE, DESTINATION, elapsed)
	var door := smoothstep(ARRIVAL, ARRIVAL + 0.5, elapsed) - smoothstep(DEPARTURE - 0.5, DEPARTURE, elapsed)
	door += smoothstep(DESTINATION, DESTINATION + 0.5, elapsed) - smoothstep(26.0, 26.5, elapsed)
	var foot := Vector2(1217,733).lerp(Vector2(1240,594), clampf((elapsed - EXIT) / (END - EXIT), 0, 1))
	return {
		"elapsed": elapsed, "bus_position": Vector2(bus_x, 844),
		"places": places, "queue": queue, "door": door, "foot": foot,
	}
