extends "res://city/outbreak.gd"
## Deterministic outcomes for the second trip and departures during transit.
var fatal := []

func ends_in_d(id: int) -> bool:
	return fatal.has(id)
