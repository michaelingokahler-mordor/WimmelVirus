class_name Outbreak
extends RefCounted
## Fictional game timing in city minutes. The city owns the clock.
const BLUE_MINUTES := 20
const RED_MINUTES := 180
const FATAL_CHANCE := 0.04
const ENCOUNTER_CHANCE := 0.012

var phase := {}
var due := {}
var rng := RandomNumberGenerator.new()

func reset(seed_value: int, ids: Array, initial: Dictionary = {}) -> void:
	rng.seed = seed_value
	phase = {}
	due = {}
	for id in ids:
		_set_phase(id,initial.get(id,&"S"),0)

func _set_phase(id: int, value: StringName, minute: int) -> void:
	phase[id] = value
	match value:
		&"E": due[id] = minute + BLUE_MINUTES
		&"I": due[id] = minute + RED_MINUTES
		_: due.erase(id)

func ends_in_d(_id: int) -> bool:
	return rng.randf() < FATAL_CHANCE

func advance_due(minute: int) -> Array:
	var removed := []
	var ready := []
	for id in due:
		if due[id] <= minute:
			ready.append(id)
	ready.sort()
	for id in ready:
		if phase[id] == &"E":
			_set_phase(id,&"I",minute)
		elif ends_in_d(id):
			_set_phase(id,&"D",minute)
			removed.append(id)
		else:
			_set_phase(id,&"R",minute)
	return removed

func accepts(_minute: int, _id: int) -> bool:
	return rng.randf() < ENCOUNTER_CHANCE

func meet(minute: int, groups: Array) -> void:
	# Resolve one draw per eligible ID in a stable order, independent of the view.
	var candidates := {}
	for group in groups:
		var has_case := false
		for id in group:
			if phase[id] == &"I":
				has_case = true
				break
		if has_case:
			for id in group:
				if phase[id] == &"S":
					candidates[id] = true
	var ids := candidates.keys()
	ids.sort()
	for id in ids:
		if accepts(minute,id):
			_set_phase(id,&"E",minute)
