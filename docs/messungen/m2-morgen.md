# M2 · Morgenverkehr in der Kleinstadt

Diese Messung dokumentiert den Stand vor dem Ausbau der oberen Straße. Für den damaligen Fahrplan und die ursprünglichen Vergleichszeiten dient Commit `97b6210`. Seit der Bus links aus dem Bild fährt, beginnt der Zoom auf den Bus drei Stadtminuten früher. Siehe [M2 mit Straßenverkehr](m2-verkehr.md).

[Arbeitsplan](../superpowers/plans/2026-12-18-stadttag.md) · [Ablauf für M8](../../game/tests/fixtures/morning.json) · [Entwicklungsplan](../entwicklungsplan.md#abnahmeprotokoll)

## Ein kompletter Stadttag

Für den Startwert 42 hat der Test alle 1.441 Minutenstände von 06:00 Uhr bis 06:00 Uhr am nächsten Morgen geprüft. Jede der 2.500 Personen war dabei genau einmal verortet. Zu jeder Minute passten die beiden Warteschlangen, die fünf Sitzplätze und die Fußwege zu den Ortsbelegungen.

Um 06:59 Uhr warten sechs Personen am Markt. Um 07:05 Uhr sind fünf im Bus. Person 7 mit der gelben Tasche bleibt am Halt. Um 07:30 Uhr hat sie ihren Sitzplatz, um 07:45 Uhr steigt sie aus und um 07:50 Uhr ist sie im Büro. Zur Mittagspause findet man sie am Café.

Beim ersten Durchlauf blieben am Büro um 16:20 Uhr eine Person und ein freier Sitz übrig. Jetzt können in der letzten Minute vor dem Schließen der Türen mehrere Wartende nacheinander einsteigen. Die Abfahrt um 16:20 Uhr hat fünf Fahrgäste, am Büro wartet niemand mehr. Der Tagestest prüft jede Abfahrt darauf, ob der Bus trotz freier Plätze jemanden an der Haltestelle zurücklässt.

| Uhrzeit | Zu Hause | Unterwegs | Am Ziel | Auf dem Tisch gezeichnet | Richtwert |
| --- | ---: | ---: | ---: | ---: | ---: |
| 07:30 | 1.732 | 183 | 585 | 161 | 160–220 |
| 10:00 | 668 | 75 | 1.757 | 113 | 80–120 |
| 12:30 | 843 | 154 | 1.503 | 154 | 140–180 |
| 17:30 | 1.521 | 108 | 871 | 129 | 100–150 |
| 23:00 | 2.319 | 17 | 164 | 20 | 10–30 |

„Unterwegs“ umfasst alle Fußgänger, Wartenden und Fahrgäste. Die Zeichenliste enthält auch Personen an Fenstern, im Park und vor dem Café. Bei Überdeckung bleibt ein Teil der Fußgänger im Hintergrund. Die Simulation führt diese Personen weiter. Im Büro nennt die Detailansicht die ganze Belegung und zeigt bis zu zwölf Personen.

Von 07:00 bis 18:45 Uhr lagen **32 von 48 Viertelstundenproben** im Bereich 120–180. Sieben lagen darunter, neun darüber. Der höchste Wert aller vollen Minuten betrug 207 um 13:09 Uhr. Die Tagespläne wurden im Versuch angepasst, insbesondere die Mittagspausen, die Heimwege und die Schichtwechsel. Die Auswertung gilt für diesen Startwert.

**Sichtprüfung** · Alle fünf Uhrzeiten wurden im Godot-Projekt in 1.280 × 720 und 1.920 × 1.080 aufgenommen. Die Gruppen vor der Schule, die Mittagspause und die beleuchteten Fenster bei Nacht sind unterscheidbar. An Kreuzungen und hinter den Haltestellen können sich einzelne Figuren verdecken. Beim ersten Durchgang lag der Platz der gelben Tasche am Café hinter dem Dach. Der neue Platz liegt rechts davon. Der Test gleicht die IDs von gezeichneten Figuren, Wartenden und Sitzenden mit der Zeichenliste ab. Im Büro behält eine Person ihren Platz, wenn jemand anderes geht. Auch ein Sprung direkt auf 12:32 Uhr ergibt die gleiche Anordnung wie der minutengenaue Lauf. Wie viele einzelne Figuren eine Testperson tatsächlich erkennt, bleibt im Spieltest zu prüfen.

## Morgenvergleich

**Messstand** · Commit `97b6210`, 18.12.2026, Windows 11 Home (Build 26300), Intel Core i9-14900HX, NVIDIA GeForce RTX 4070 Laptop GPU, Treiber 621.47. Godot 4.5.1 .NET, OpenGL-Kompatibilitätsmodus, Spielfenster 1.920 × 1.080, Begrenzung auf 60 Bilder/s. Die Zeitwerte messen die Abstände zwischen zwei fertig gezeichneten Bildern im Godot-Projekt in Millisekunden. Das 95. Perzentil ist der Wert, den 95 % der Abstände höchstens erreichen.

Für die vier Läufe startet dieselbe Stadt um 06:00 Uhr. Die Messung reicht nach dem Vorlauf von Minute 30 bis Minute 180 (06:30–09:00 Uhr). Eine Fahrt bleibt in der Übersicht, eine wechselt zwischen Tisch, Haltestelle, Bus und Büro. Beide laufen bei 1× und 2×. Der separate Zustandstest vergleicht bei jeder der 151 Stadtminuten Orte, aktuelle Wege, nächste Ziele, Warteschlangen und Sitze. Alle vier Folgen waren gleich. Der Test beschleunigt die Kamerafahrten gezielt. Der gerenderte Vergleich misst sie bei normaler Dauer. Während der automatischen Messung ignoriert das Fenster Mausklicks. So bleiben Kamera und Tempo im vorgegebenen Ablauf.

| Lauf | Bilder | Ø Bilder/s | Wechsel | Median (ms) | 95. Perzentil (ms) | Maximum (ms) | Uhrzeit und Ansicht beim Maximum |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1× Übersicht | 4.383 | 58,4 | 0 | 16,69 | 19,78 | 34,80 | 06:58 · Stadt |
| 1× mit Zoom | 4.210 | 56,1 | 12 | 16,68 | 25,49 | 50,01 | 08:04 · Marktplatz im Übergang |
| 2× Übersicht | 2.018 | 53,7 | 0 | 17,35 | 23,66 | 42,88 | 08:00 · Stadt |
| 2× mit Zoom | 2.241 | 59,8 | 12 | 16,67 | 17,05 | 40,97 | 07:04 · Marktplatz im Übergang |

Alle 24 Kamerafahrten wurden abgeschlossen. Beide Läufe ohne Zoom blieben durchgehend in der Stadtübersicht. Die vier Läufe dauerten 75,01 und 75,00 Sekunden bei 1× sowie 37,55 und 37,50 Sekunden bei 2×. Ein früherer Durchgang mit einem ungeplanten Wechsel ins Büro wurde verworfen.

41 von 12.852 Bildabständen dauerten länger als eine Dreißigstelsekunde. Der längste Abstand betrug 50,01 ms bei der Rückkehr vom Marktplatz zur Stadt um 08:04 Uhr bei 1×. Bei 2× betrug der längste Bildabstand auf demselben Weg um 07:04 Uhr 40,97 ms. Für M8 beide Rückfahrten erneut prüfen und die Auslastung des Rechners mitprotokollieren. Die einzelnen Messungen erklären die Schwankungen noch nicht.

### Längster Bildabstand je Kamerafahrt

| Stadtzeit | Ziel | 1× (ms) | 2× (ms) |
| --- | --- | ---: | ---: |
| 06:52 | Marktplatz | 24,28 | 16,76 |
| 07:04 | Stadt | 38,89 | 40,97 |
| 07:10 | Bus | 29,58 | 16,82 |
| 07:20 | Stadt | 37,64 | 19,00 |
| 07:30 | Büro | 29,78 | 17,52 |
| 07:50 | Stadt | 45,46 | 24,97 |
| 07:52 | Marktplatz | 23,32 | 24,06 |
| 08:04 | Stadt | 50,01 | 27,45 |
| 08:10 | Bus | 39,42 | 18,23 |
| 08:20 | Stadt | 23,97 | 21,00 |
| 08:30 | Büro | 18,16 | 17,10 |
| 08:50 | Stadt | 23,27 | 24,50 |

## Vergleich wiederholen

Im Repository mit der Godot-Konsole als `godot` im Suchpfad ausführen.

```powershell
godot --headless --path game --import
godot --headless --path game --script res://tests/run.gd
godot --path game --resolution 1920x1080 --script res://tests/morning.gd
```

Der Test schreibt `build/m2-tag.csv`. Die vier Läufe erzeugen `build/m2-morgen.json` und je eine CSV-Datei mit den Bildabständen. Diese Dateien lassen sich lokal neu erzeugen. Das Skript hält Ortswechsel und Startwert in [morning.json](../../game/tests/fixtures/morning.json) fest. Für M8 dieselbe Folge auf derselben Hardware wiederholen und Änderungen an Godot-Version, Grafiktreiber und Bildeinstellungen festhalten.

Die Werte beschreiben den Prototyp mit diesem Stadtbild und diesem Rechner. Die grafisch fertige Stadt, Begegnungen, Maßnahmen und Zeitung fehlen in dieser Messung.
