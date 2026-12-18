class_name Encounters
extends RefCounted

const GROUP_SIZE := 8
const REGULAR := [&"office",&"school",&"workshop"]
const PUBLIC := [&"market",&"park",&"cafe"]
const WAITING := [&"stop_market",&"stop_office",&"garage_west",&"garage_east"]

## Each ID keeps its desk or classroom group even when colleagues leave.
static func prepare(people: Dictionary) -> Dictionary:
	var ids := people.keys()
	ids.sort()
	var result := {}
	var sizes := {}
	for id in ids:
		var goal: StringName = people[id].get("goal",&"")
		if goal in REGULAR:
			var number: int = sizes.get(goal,0)
			result[id] = floori(number/float(GROUP_SIZE))
			sizes[goal] = number+1
	return result

static func groups(day: CityDay) -> Array:
	var result := []
	for site in day.members:
		var ids: Array = day.members[site]
		if ids.size() < 2:
			continue
		if site in REGULAR:
			var teams := {}
			for id in ids:
				var number: int = day.cohorts.get(id,-1)
				if not teams.has(number):
					teams[number] = []
				teams[number].append(id)
			result.append_array(teams.values())
		elif site in PUBLIC:
			var ordered := ids.duplicate()
			ordered.sort()
			for i in range(0,ordered.size(),GROUP_SIZE):
				result.append(ordered.slice(i,i+GROUP_SIZE))
		elif site in WAITING or String(site).begins_with("home_"):
			result.append(ids)
	# Neither the combined car index nor the combined walk index is a room.
	for car in day.cars.values():
		if car.ids.size() > 1:
			result.append(car.ids)
	if day.members.bus.size() > 1:
		result.append(day.seats.filter(func(id): return id != 0))
	return result
