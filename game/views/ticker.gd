extends "res://views/paint.gd"

var headline := ""

func render(state: Dictionary) -> void:
	var t: int = state.minute
	var message := "Guten Morgen! Die erste Linie 1 fährt um 06:35 Uhr vom Marktplatz ab."
	if t == CityDay.END:
		message = "Ein Tag in der Kleinstadt ist vorbei. Mit „Neu starten“ kannst du ihn noch einmal erleben."
	elif t >= 900:
		message = "Die letzte Linie 1 ist am Marktplatz angekommen. Jetzt geht es zu Fuß weiter."
	elif state.last_full >= 0 and t - state.last_full < 10:
		message = "Linie 1 voll – Fahrgäste warten auf den nächsten Bus."
	elif state.service.open:
		var stop := "Büro" if state.service.inbound else "Marktplatz"
		message = "Die Linie 1 hält am %s. Noch %d von 5 Plätzen frei." % [stop,5-state.counts.bus]
	elif state.service.running:
		var stop := "Marktplatz" if state.service.inbound else "Büro"
		message = "Die Linie 1 fährt zum %s. Im Büro sind gerade %d Personen." % [stop,state.counts.office]
	if message != headline:
		headline = message
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,54), INK)
	draw_rect(Rect2(0,0,174,54), Color("c93936"))
	disc(22,27,5,PAPER)
	lettering("STADTFUNK",38,34,19,Color.WHITE,900)
	lettering(headline,194,34,19,PAPER,600)
