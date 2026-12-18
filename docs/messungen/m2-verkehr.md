# M2 · Verkehr und Alltag im Zoom

[Entwicklungsplan](../entwicklungsplan.md#m2--ein-tag-mit-2500-einwohnern) · [Vorherige Messung](m2-morgen.md) · [Testablauf](../../game/tests/fixtures/morning.json)

Geprüft wurde der Stand `26d6225` vom 18. Dezember 2026 mit Startwert 42. Alle 18 Tests in [run.gd](../../game/tests/run.gd) bestanden. Die Windows-Version startete mit Grafik und lief auch ohne Anzeige über die Länge eines Stadttags.

## Was die Statistik zählt

Um 07:10 Uhr sind fünf Personen im Bus. Der Bus hat den linken Rand verlassen und ist auf der rechten Seite noch nicht zu sehen. Die Übersicht zeichnet in diesem Moment keinen der fünf Fahrgäste. Die Sitzbelegung bleibt erhalten. Wer im Bus bleibt, sieht dieselben Passagiere weiterfahren.

Das [Tagesprotokoll](../../game/tests/day_report.gd) unterscheidet `vehicles` und `drawn_vehicles` für die Autos sowie `bus` und `drawn_bus_riders` für Fahrgäste. Die Spalte `car` zählt alle Personen in Autos einschließlich der Fahrer. Die sichtbaren Personen beziehen sich auf die Übersicht. Im Büro nennt die Detailansicht die aktuelle Zahl im Raum und die Zahl der dargestellten Personen.

Die Kleinstadt zeichnet noch jedes fahrende Auto. In größeren Szenarien soll eine [Auswahl](../spielkonzept.md#wie-viel-verkehr-auf-den-tisch-passt) die Straßen lesbar halten. Die Schritte 7.7 und 8.7 beschreiben Umsetzung und Vergleichstest.

## Ein Tag mit Fahrgemeinschaften

| Uhrzeit | Zu Hause | Unterwegs | Am Ziel | Autos | Personen in Autos | Personen auf dem Tisch |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 07:30 | 1.745 | 193 | 562 | 5 | 15 | 162 |
| 10:00 | 673 | 81 | 1.746 | 4 | 5 | 116 |
| 12:30 | 833 | 158 | 1.509 | 3 | 3 | 153 |
| 17:30 | 1.512 | 120 | 868 | 6 | 13 | 140 |
| 23:00 | 2.319 | 18 | 163 | 2 | 2 | 21 |

Zu jedem der 1.441 Minutenstände waren alle 2.500 Einwohner genau einmal verortet. „Unterwegs“ enthält auch beide Garagen und Haltestellen. Am stärksten war der Autoverkehr um 08:54 Uhr mit neun Wagen und 19 Personen. Die höchste Zahl gezeichneter Figuren lag bei 209 um 09:18 Uhr. Von den 48 Viertelstundenproben zwischen 07:00 und 18:45 Uhr lagen 33 im Bereich von 120 bis 180, drei darunter und zwölf darüber.

### Was sich mit der Belegungsgrenze ändert

Für zwei vollständige Tage mit identischem Startwert galt die jeweilige Grenze von 06:00 Uhr an. Gezählt wurde jede Abfahrt genau einmal in ihrer Startminute. Eine Fahrt mit drei Insassen zählt als eine Autofahrt und drei Personenfahrten. Auch Fahrer zählen mit.

| Belegung | Personen mit Autofahrten | Personenfahrten | Autofahrten | Um 07:30 Uhr unterwegs | Höchste Zahl gleichzeitiger Autos |
| --- | ---: | ---: | ---: | --- | ---: |
| Bis 3 | 249 | 588 | 337 | 5 Autos mit 15 Personen | 9 |
| 1 | 249 | 588 | 588 | 14 Autos mit 14 Personen | 18 |

Bei erlaubten Fahrgemeinschaften waren 171 Autos mit einer Person, 81 mit zwei und 85 mit drei Personen besetzt. Bei Einzelbelegung waren für die gleichen Wege 251 zusätzliche Autofahrten nötig. Weil die Wagen zu unterschiedlichen Zeiten abfahren, weicht die Personenzahl zu einem einzelnen Zeitpunkt ab. In beiden Läufen erreichten alle 2.500 Einwohner bis zum nächsten Morgen ihr Zuhause.

Bei einem Wechsel während der Fahrt bestimmt die neue Grenze die nächste Abfahrt. Der Test wechselt während einer Dreierfahrt auf **1**, prüft die Belegung jedes neu gestarteten Wagens bis zum nächsten Morgen und testet im zweiten Durchgang auch die Lockerung. Die Zuordnung zu den späteren Maßnahmen ist in Schritt 5.6 vorgesehen.

## Die drei Detailansichten

- **Marktplatz** · Die Schlange rückt zur Tür vor. Wer gerade einsteigt, erscheint erst auf der Stufe und dann auf dem Sitz.
- **Linie 1** · Die Kabine bleibt links. Fahrgäste lesen, schauen aufs Handy und bewegen sich während der Fahrt. Im Zoom zieht der Platz auch zwischen den beiden Tischrändern vorbei.
- **Büro** · Im Ausschnitt sind bis zu acht Personen beschäftigt. Sie tippen, holen Wasser, bringen Papiere und besprechen etwas am Tisch. Auch die Figur mit der gelben Tasche bewegt sich im Raum. Wer in der Simulation gegangen ist, erscheint dort nicht mehr.

Die Bewegungen folgen der Spielzeit. Die Detailansichten ändern keine Wege und erzeugen keine zusätzlichen Einwohner. Ob die Handlungen nach längerem Beobachten abwechslungsreich genug bleiben und ob die Spieler die Tasche ohne Hinweis wiederfinden, bleibt offen.

## Morgenvergleich mit Grafik

Godot 4.5.1 .NET, OpenGL-Kompatibilitätsmodus, Windows 11 Home, Intel Core i9-14900HX, GeForce RTX 4070 Laptop, 1.920 × 1.080, Begrenzung auf 60 Bilder/s. Die vier Durchgänge umfassen 06:30 bis 09:00 Uhr. Im separaten Zustandstest stimmten die Belegungen in allen 151 Minuten bei beiden Tempi mit und ohne Kamerafahrten überein.

Der Zoom in den Bus startet um 07:07 und 08:07 Uhr. Die früheren Zeiten 07:10 und 08:10 fielen auf den neuen Übergang außerhalb des Bildes. Die geänderte Kamerafolge und die nicht kontrollierte Auslastung des Rechners schränken den Vergleich mit dem früheren Messstand ein.

| Lauf | Bilder | Ø Bilder/s | Wechsel | 95. Perzentil (ms) | Maximum (ms) | Stadtzeit und Ansicht beim Maximum |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 1× Übersicht | 4.244 | 56,6 | 0 | 21,02 | 37,48 | 07:01 · Stadt |
| 1× mit Zoom | 4.392 | 58,5 | 12 | 19,52 | 35,59 | 07:04 · Marktplatz im Übergang |
| 2× Übersicht | 1.841 | 49,1 | 0 | 25,96 | 38,87 | 08:40 · Stadt |
| 2× mit Zoom | 2.193 | 58,5 | 12 | 19,69 | 37,39 | 08:22 · Stadt |

Alle 24 Kamerafahrten erreichten ihr Ziel. Von 12.670 Bildabständen dauerten 31 länger als eine Dreißigstelsekunde. Die Werte gelten für diesen Prototyp auf dem Testrechner. Für größere Städte liegen noch keine Messungen vor.

Die [Befehle in der README](../../README.md#test-und-windows-export) erzeugen `build/m2-tag.csv`, `build/m2-morgen.json` und vier CSV-Dateien mit Bildabständen. Diese Dateien lassen sich für spätere Vergleiche mit demselben Startwert neu erstellen.
