class_name CityFrame
extends RefCounted
## Only the occupancy lists relevant to the visible town change on the minute.
## The city owns routes and seats. Camera motion consumes no simulated time.

var _minute := -1
var _fixed: Dictionary

static func clock_text(t: int) -> String:
	var minutes := (t+360)%1440
	return "%02d:%02d" % [floori(minutes/60.0),minutes%60]

static func sample_places(ids: Array, capacity: int) -> Array:
	var result := ids.slice(0,capacity)
	if ids.has(7) and not result.has(7):
		result[-1] = 7
	return result

func _read_minute(day: CityDay) -> void:
	var m := day.members
	var away: int = m.school.size()+m.office.size()+m.workshop.size()+m.cafe.size()+m.market.size()+m.park.size()
	var out: int = m.walk.size()+m.bus.size()+m.stop_market.size()+m.stop_office.size()
	var counts := {"stop":m.stop_market.size(),"office":m.office.size(),"bus":m.bus.size(),
		"home":day.people.size()-out-away,"away":away,"out":out}
	_fixed = {"minute":day.minute,"time":clock_text(day.minute),"counts":counts,
		"focus":day.places.get(7,&""),"office":sample_places(m.office,12),
		"queues":day.queues.duplicate(true),"seats":day.seats.duplicate(),"last_full":day.last_full}
	_minute = day.minute

func build(day: CityDay, fraction: float) -> Dictionary:
	if _minute != day.minute:
		_read_minute(day)
	var frame := _fixed.duplicate()
	var service := Line1.service(day.minute,fraction)
	frame.bus_position = service.position
	frame.inbound = service.inbound
	frame.door = 1.0 if service.open else 0.0
	frame.service = service
	frame.now = day.minute + fraction
	var walkers := {}
	for id in day.walks:
		var pos := Routes.position_on(day.walks[id],frame.now)
		var lane := Vector2((id*23)%27 - 13,(id*13)%21 - 10)
		walkers[id] = pos + lane
	frame.walkers = walkers
	return frame
