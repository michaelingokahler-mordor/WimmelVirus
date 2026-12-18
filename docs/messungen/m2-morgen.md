# M2 · Morgenverkehr in der Kleinstadt

[Arbeitsplan](../superpowers/plans/2026-12-18-stadttag.md) · [Ablauf für M8](../../game/tests/fixtures/morning.json) · [Entwicklungsplan](../entwicklungsplan.md#abnahmeprotokoll)

## Ein kompletter Stadttag

Für den Startwert 42 hat der Test alle 1.441 Minutenstände von 06:00 Uhr bis 06:00 Uhr am nächsten Morgen geprüft. Jede der 2.500 Personen war dabei genau einmal verortet. Zu jeder Minute passten die beiden Warteschlangen, die fünf Sitzplätze und die Fußwege zu den Ortsbelegungen.

Um 06:59 Uhr warten sechs Personen am Markt. Um 07:05 Uhr sind fünf im Bus. Person 7 mit der gelben Tasche bleibt am Halt. Um 07:30 Uhr hat sie ihren Sitzplatz, um 07:45 Uhr steigt sie aus und um 07:50 Uhr ist sie im Büro. Zur Mittagspause findet man sie am Café.

| Uhrzeit | Zu Hause | Unterwegs | Am Ziel | Auf dem Tisch gezeichnet | Richtwert |
| --- | ---: | ---: | ---: | ---: | ---: |
| 07:30 | 1.732 | 183 | 585 | 161 | 160–220 |
| 10:00 | 668 | 75 | 1.757 | 113 | 80–120 |
| 12:30 | 843 | 154 | 1.503 | 154 | 140–180 |
| 17:30 | 1.520 | 109 | 871 | 131 | 100–150 |
| 23:00 | 2.319 | 17 | 164 | 20 | 10–30 |

„Unterwegs“ umfasst alle Fußgänger, Wartenden und Fahrgäste. Die Zeichenliste enthält auch Personen an Fenstern, im Park und vor dem Café. Bei Überdeckung bleibt ein Teil der Fußgänger im Hintergrund. Die Simulation führt diese Personen weiter. Im Büro nennt die Detailansicht die ganze Belegung und zeigt bis zu zwölf Personen.

Von 07:00 bis 18:45 Uhr lagen **32 von 48 Viertelstundenproben** im Bereich 120–180. Sieben lagen darunter, neun darüber. Der höchste Wert aller vollen Minuten betrug 207 um 13:09 Uhr. Die Tagespläne wurden im Versuch angepasst, insbesondere die Mittagspausen, die Heimwege und die Schichtwechsel. Die Auswertung gilt für diesen Startwert.

**Sichtprüfung** · Alle fünf Uhrzeiten wurden im Godot-Projekt in 1.280 × 720 und 1.920 × 1.080 aufgenommen. Die Gruppen vor der Schule, die Mittagspause und die beleuchteten Fenster bei Nacht sind unterscheidbar. An Kreuzungen und hinter den Haltestellen können sich einzelne Figuren verdecken. Beim ersten Durchgang lag der Platz der gelben Tasche am Café hinter dem Dach. Der neue Platz liegt rechts davon. Die Tabelle zählt IDs der Zeichenliste. Wie viele davon eine Testperson tatsächlich erkennt, bleibt im Spieltest zu prüfen.

## Morgenvergleich

**Messstand** · Commit `a747974`, 18.12.2026, Windows 11 Home (Build 26300), Intel Core i9-14900HX, NVIDIA GeForce RTX 4070 Laptop GPU, Treiber 621.47. Godot 4.5.1 .NET, OpenGL-Kompatibilitätsmodus, Spielfenster 1.920 × 1.080, Begrenzung auf 60 Bilder/s. Die Zeitwerte messen die Abstände zwischen zwei fertig gezeichneten Bildern im Godot-Projekt in Millisekunden. Das 95. Perzentil ist der Wert, den 95 % der Abstände höchstens erreichen.

Für die vier Läufe startet dieselbe Stadt um 06:00 Uhr. Die Messung reicht nach dem Vorlauf von Minute 30 bis Minute 180 (06:30–09:00 Uhr). Eine Fahrt bleibt in der Übersicht, eine wechselt zwischen Tisch, Haltestelle, Bus und Büro. Beide laufen bei 1× und 2×. Der separate Zustandstest vergleicht bei jeder der 151 Stadtminuten Orte, aktuelle Wege, nächste Ziele, Warteschlangen und Sitze. Alle vier Folgen waren gleich. Der Test beschleunigt die Kamerafahrten gezielt. Der gerenderte Vergleich misst sie bei normaler Dauer.

| Lauf | Bilder | Wechsel | Median (ms) | 95. Perzentil (ms) | Maximum (ms) | Uhrzeit und Ansicht beim Maximum |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 1× Übersicht | 4.476 | 0 | 16,66 | 16,94 | 33,41 | 08:02 · Stadt |
| 1× mit Zoom | 4.493 | 12 | 16,66 | 16,92 | 34,26 | 08:05 · Stadt |
| 2× Übersicht | 2.246 | 0 | 16,67 | 16,87 | 33,28 | 08:13 · Stadt |
| 2× mit Zoom | 2.245 | 12 | 16,67 | 16,94 | 41,59 | 08:04 · Marktplatz im Übergang |

Alle 24 Kamerafahrten wurden abgeschlossen. Die vier Läufe erreichten im Mittel jeweils 59,7 bis 59,9 Bilder/s. Sechs von 13.460 Bildabständen lagen über 33,33 ms. Am längsten dauerte die Rückkehr vom Marktplatz zur Stadt um 08:04 Uhr bei 2× mit 41,59 ms. Bei der Wiederholung in M8 besonders diese Rückkehr beobachten. Der Einzelwert erlaubt noch keine Aussage über die Ursache.

### Längster Bildabstand je Kamerafahrt

| Stadtzeit | Ziel | 1× (ms) | 2× (ms) |
| --- | --- | ---: | ---: |
| 06:52 | Marktplatz | 17,06 | 16,92 |
| 07:04 | Stadt | 24,50 | 22,37 |
| 07:10 | Bus | 16,84 | 16,93 |
| 07:20 | Stadt | 19,60 | 23,34 |
| 07:30 | Büro | 33,26 | 17,87 |
| 07:50 | Stadt | 33,59 | 25,84 |
| 07:52 | Marktplatz | 24,71 | 17,07 |
| 08:04 | Stadt | 28,22 | 41,59 |
| 08:10 | Bus | 17,02 | 16,85 |
| 08:20 | Stadt | 22,24 | 23,89 |
| 08:30 | Büro | 16,81 | 16,85 |
| 08:50 | Stadt | 31,28 | 29,60 |

## Vergleich wiederholen

Im Repository mit der Godot-Konsole als `godot` im Suchpfad ausführen.

```powershell
godot --headless --path game --import
godot --headless --path game --script res://tests/run.gd
godot --path game --resolution 1920x1080 --script res://tests/morning.gd
```

Der Test schreibt `build/m2-tag.csv`. Die vier Läufe erzeugen `build/m2-morgen.json` und je eine CSV-Datei mit den Bildabständen. Diese Dateien lassen sich lokal neu erzeugen. Das Skript hält Ortswechsel und Startwert in [morning.json](../../game/tests/fixtures/morning.json) fest. Für M8 dieselbe Folge auf derselben Hardware wiederholen und Änderungen an Godot-Version, Grafiktreiber und Bildeinstellungen festhalten.

Die Werte beschreiben den Prototyp mit diesem Stadtbild und diesem Rechner. Die grafisch fertige Stadt, Begegnungen, Maßnahmen und Zeitung fehlen in dieser Messung.
