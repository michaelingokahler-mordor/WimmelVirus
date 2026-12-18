class_name HealthStats
extends RefCounted

var sick_curve := PackedInt32Array()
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

func public_counts() -> Dictionary:
	return {"quiet":quiet,"sick":sick,"recovered":recovered,"dead":dead}
