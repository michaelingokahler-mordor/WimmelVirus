class_name HealthCases
extends RefCounted

static func initial(name: StringName) -> Dictionary:
	match name:
		&"hidden": return {1:&"E"}
		&"clear": return {1:&"R"}
		&"counts":
			var result := {}
			var id := 1
			for group in [[&"I",146],[&"R",62],[&"D",8],[&"E",14]]:
				for i in group[1]:
					result[id] = group[0]
					id += 1
			return result
	push_error("Unbekannter Teststand " + String(name))
	return {}
