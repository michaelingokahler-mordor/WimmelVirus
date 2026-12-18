extends "res://views/paint.gd"

var headline := ""

func render(state: Dictionary) -> void:
	var message := "Guten Morgen! Die Linie 1 fährt vom Marktplatz zum Büro."
	if state.elapsed >= 30:
		message = "Die gelbe Tasche ist im Büro angekommen. Die nächste Fahrt startet mit „Neu starten“."
	elif state.elapsed >= 25:
		message = "Noch ein kurzer Fußweg über den Platz, dann beginnt der Arbeitstag."
	elif state.elapsed >= 15:
		message = "Die Linie 1 verlässt den Marktplatz. Nächster Halt am Büro."
	elif state.elapsed >= 10:
		message = "Die gelbe Tasche fährt jetzt mit. Wer entdeckt sie im Bus?"
	elif state.elapsed >= 5:
		message = "Der Bus hält am Marktplatz. Drei Fahrgäste wollen einsteigen."
	if message != headline:
		headline = message
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,54), INK)
	draw_rect(Rect2(0,0,174,54), Color("c93936"))
	disc(22,27,5,PAPER)
	lettering("STADTFUNK",38,34,19,Color.WHITE,900)
	lettering(headline,194,34,19,PAPER,600)
