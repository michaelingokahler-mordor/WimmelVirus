class_name Line1
extends RefCounted

const FIRST := 30
const LAST := 900
const MARKET := Vector2(446,844)
const OFFICE := Vector2(1125,844)

static func service(minute: int, fraction := 0.0) -> Dictionary:
	var running := minute >= FIRST and minute < LAST
	var phase := minute % 30 if running else 0
	var inbound := phase >= 15
	var stop := &"office" if inbound else &"market"
	var progress := smoothstep(5.0,15.0,phase % 15 + fraction)
	var position := OFFICE.lerp(MARKET,progress) if inbound else MARKET.lerp(OFFICE,progress)
	return {"stop":stop, "inbound":inbound, "position":position, "running":running,
		"open":running and phase % 15 < 5, "arrival":(running and phase % 15 == 0) or minute == LAST,
		"last_call":running and phase % 15 == 4, "departure":running and phase % 15 == 5}
