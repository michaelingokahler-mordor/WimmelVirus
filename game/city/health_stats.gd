class_name HealthStats
extends RefCounted

var sick_curve := PackedInt32Array()
var exposed_curve := PackedInt32Array()
var ever_sick := 0
var quiet := 0
var sick := 0
var recovered := 0
var dead := 0

func record(minute: int, phase: Dictionary) -> void:
	assert(minute == sick_curve.size())
	var values := phase.values()
	sick = values.count(&"I")
	recovered = values.count(&"R")
	dead = values.count(&"D")
	quiet = values.size() - sick - recovered - dead
	sick_curve.append(sick)
	exposed_curve.append(values.count(&"E"))
	# R and D are final in this scenario, so nobody is counted twice.
	ever_sick = sick + recovered + dead

func is_active() -> bool:
	return sick > 0 or (not exposed_curve.is_empty() and exposed_curve[-1] > 0)

static func sick_here(ids: Array, phase: Dictionary) -> int:
	var count := 0
	for id in ids:
		if phase[id] == &"I":
			count += 1
	return count

func public_counts() -> Dictionary:
	return {"quiet":quiet,"sick":sick,"recovered":recovered,"dead":dead}
