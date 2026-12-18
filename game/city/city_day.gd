class_name CityDay
extends RefCounted

const END := 1440
const SITES := [&"office",&"school",&"cafe",&"park",&"workshop",&"market",&"stop_market",&"stop_office",&"walk",&"bus"]

var minute := 0
var people := {}
var places := {}
var members := {}

func reset(seed_value: int, roster: Dictionary = {}) -> void:
	minute = 0
	people = Population.generate(seed_value) if roster.is_empty() else roster.duplicate(true)
	places = {}
	for id in people:
		places[id] = people[id].home
	_rebuild_members()

func _rebuild_members() -> void:
	members = {}
	for site in SITES:
		members[site] = []
	for id in places:
		var site: StringName = places[id]
		if not members.has(site):
			members[site] = []
		members[site].append(id)

func snapshot() -> Dictionary:
	return {"minute": minute, "people": people, "places": places, "members": members}.duplicate(true)
