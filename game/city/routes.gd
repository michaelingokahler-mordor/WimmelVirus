class_name Routes
extends RefCounted
## Junctions and entrances in the 1536 by 1024 town artwork. Households
## can share a doorway while still occupying separate apartments.

const NODES := [
	Vector2(223,232),Vector2(334,232),Vector2(568,232),Vector2(770,232),Vector2(950,232),Vector2(1174,232),Vector2(1300,232),
	Vector2(321,438),Vector2(574,411),Vector2(572,513),Vector2(766,504),Vector2(982,511),Vector2(975,414),Vector2(1227,426),
	Vector2(150,491),Vector2(469,459),Vector2(530,655),Vector2(958,664),Vector2(1439,513),
	Vector2(189,693),Vector2(365,690),Vector2(562,692),Vector2(755,692),Vector2(951,693),Vector2(1239,689),Vector2(1437,690),
	Vector2(770,198),Vector2(1310,215),Vector2(1240,653),Vector2(764,472),Vector2(371,661),Vector2(643,614),
	Vector2(378,732),Vector2(1072,732),Vector2(469,232),Vector2(1017,234),Vector2(546,402),Vector2(1164,410),
	Vector2(276,413),Vector2(160,663),Vector2(208,219),Vector2(1325,218),Vector2(1411,472),Vector2(1332,435),
	Vector2(348,130),Vector2(557,161),Vector2(933,121),Vector2(1155,160)
]
const STREETS := [
	[40,0,1,2,3,4,5,6,41],[1,7,38],[7,14],[7,15,8,2],[8,9,10,11,12,4],
	[12,37,13,5],[13,43,42,18,25],[9,16,21],[16,31],[11,17,23],
	[19,20,21,22,23,24,25],[26,3],[27,6],[28,24],[29,10],[30,20],
	[32,20],[33,24],[34,2],[35,4],[36,8],[39,19],[44,1],[45,2],[46,4],[47,5]
]
const DOORS := {&"school":26,&"workshop":27,&"office":28,&"park":29,&"cafe":30,&"market":31,
	&"stop_market":32,&"stop_office":33,&"garage_west":40,&"garage_east":41}
const HOMES := [39,0,34,35,36,37,38,42,43,44,45,46,47,14]
var graph := AStar2D.new()

func _init() -> void:
	for i in NODES.size():
		graph.add_point(i,NODES[i])
	for street in STREETS:
		for i in range(1,street.size()):
			graph.connect_points(street[i-1],street[i])

static func _node(site: StringName) -> int:
	if DOORS.has(site):
		return DOORS[site]
	return HOMES[(String(site).get_slice("_",1).to_int()-1) % HOMES.size()]

static func west_home(home: StringName) -> bool:
	return NODES[_node(home)].x < 770

func path(from_id: StringName, to_id: StringName) -> PackedVector2Array:
	return graph.get_point_path(_node(from_id),_node(to_id))

static func distance(points: PackedVector2Array) -> float:
	var length := 0.0
	for i in range(1,points.size()):
		length += points[i-1].distance_to(points[i])
	return length

static func position_on(walk: Dictionary, now: float) -> Vector2:
	var points: PackedVector2Array = walk.points
	var remaining: float = walk.length * clampf((now-walk.start) / (walk.finish-walk.start),0.0,1.0)
	for i in range(1,points.size()):
		var segment := points[i-1].distance_to(points[i])
		if remaining <= segment:
			return points[i-1].move_toward(points[i],remaining)
		remaining -= segment
	return points[-1]
