# M3 · Der erste Fall

[Arbeitsplan](../superpowers/plans/2026-12-18-erster-fall.md) · [Testfahrt starten](../../README.md#die-zweite-busfahrt-nachspielen) · [M2 zum Vergleich](m2-verkehr.md)

## Die zweite Busfahrt

Der [feste Prüflauf](../../game/tests/second_bus.gd) beginnt um 07:25 Uhr in Pause. Er verwendet den Fahrplan und die Personen aus dem Spiel. Die [Testklasse](../../game/tests/fixtures/first_case.gd) legt fest, welche Begegnung zur Ansteckung führt. Die beiden Personen müssen tatsächlich zusammen im Bus sitzen. Verschiebt man die Abfahrt der Person 6 auf 07:41 Uhr, bleibt die Figur mit der gelben Tasche in S.

| Uhrzeit | Beobachtung im festen Prüflauf | Krank vor Ort | Krank in der Stadt |
| --- | --- | ---: | ---: |
| 07:29 | Haltestelle, eine rote Figur steht direkt hinter der gelben Tasche | 1 | 1 |
| 07:30 | Linie 1, die Person mit Tasche sitzt allein im Bus | 0 | 1 |
| 07:31 | Linie 1, die rote Figur steigt ein | 1 | 1 |
| 07:40 | Fünf Fahrgäste, keiner auf dem Tisch sichtbar. Im Busdetail bleibt die Tasche bei einer blauen Figur. | 1 | 1 |
| 07:50 | Büro, acht von 248 Anwesenden sind zu sehen. Die kranke Person ist außerhalb des Bildes. | 1 | 1 |
| 08:00 | Büro, acht von 279 Anwesenden sind zu sehen. Die Person mit der Tasche ist jetzt rot. | 2 | 2 |

Die Ansteckung zählt ab Minute 100 als E. Bis einschließlich Minute 119 bleibt die Figur blau. Ab Minute 120 steigt die rote Kurve. Die rückblickende Reihe für E ist im Stadtzustand gespeichert. Die sichtbare Auswertung folgt in M4.

## Ein ganzer Tag mit Spielzufall

Startwert 42, ein erster Fall, Fahrgemeinschaften bis drei Personen. Der normale Spieltag und die feste Testfahrt haben unterschiedliche Verläufe. Im normalen Durchgang waren **höchstens 11 Personen gleichzeitig krank**. Insgesamt erreichten 24 Personen I. Am nächsten Morgen gab es 2.476 Unauffällige, 0 Kranke, 23 Genesene und 1 verstorbene Person. Das ist ein Ergebnis für die fiktiven Spielwerte dieses Durchgangs.

Alle 28 [automatischen Tests](../../game/tests/run.gd) bestanden. Die 18 Tests aus M2 laufen mit einer Stadt ohne ersten Fall. Die zehn neuen Tests prüfen die Zustände und die Anzeige. Für alle 1.441 Minutenstände haben wir die 2.500 IDs, Orte, Sitzplätze, Gesundheitsgruppen und beide Zeitreihen nachgezählt. Ein einziger großer Zeitschritt ergab denselben Endstand. Start, Pause im Zoom, Rückkehr zum Tisch und Neustart wurden mitgeprüft.

Im [Referenzstand](../../game/tests/fixtures/health_cases.gd) zählen 2.270 Personen in S und 14 in E gemeinsam als 2.284 Unauffällige. Im leeren Büro stand die rote Kurve bei 146. Zusammen mit 62 Genesenen und 8 Verstorbenen waren 216 Einwohner mindestens einmal krank. Im zweiten Teststand gab es nur eine Person in E und keine in I. Die Kurve stieg in Minute 20 von 0 auf 1. Ohne E und ohne I meldete die Simulation den Ausbruch als beendet.

## Morgenvergleich mit Grafik

Der [gespeicherte Morgen](../../game/tests/fixtures/morning.json) reicht von 06:30 bis 09:00 Uhr. Im Zustandstest liefen Tisch und Kamerafahrten bei 1× und 2×. Für alle 151 Minuten stimmten innerhalb jeder Reihe die Belegungen, Gesundheitszustände, Termine, Zufallszustände und Verläufe überein. Das galt auch in der zweiten M3-Reihe, in der ab 07:15 Uhr nur noch Einzelpersonen neue Autofahrten begannen. Die Messung der Bildzeiten lief separat mit der normalen Belegung.

Prüfstand vom 18. Dezember 2026 mit Spielcode `ac023a7`, [Messskript](../../game/tests/morning.gd) aus M3. Godot 4.5.1 .NET, OpenGL-Kompatibilitätsmodus, Windows 11, Intel Core i9-14900HX, GeForce RTX 4070 Laptop, 1.920 × 1.080 und Begrenzung auf 60 Bilder/s. Die vier CSV-Dateien und die Zusammenfassung liegen nach dem Lauf unter `build/m3-morgen/`.

| Lauf | Bilder | Ø Bilder/s M3 | Ø Bilder/s M2 | Median ms | 95. Perzentil ms | Maximum ms | Zeit und Ansicht beim Maximum |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1× Übersicht | 4.173 | 55,6 | 56,6 | 16,98 | 22,17 | 33,54 | 07:07 · Tisch |
| 1× mit Zoom | 4.409 | 58,8 | 58,5 | 16,68 | 19,28 | 33,20 | 08:24 · Tisch |
| 2× Übersicht | 2.135 | 56,9 | 49,1 | 16,73 | 20,62 | 34,82 | 07:11 · Tisch |
| 2× mit Zoom | 2.220 | 59,2 | 58,5 | 16,68 | 18,26 | 34,97 | 08:36 · Büro |

Alle 24 Kamerafahrten erreichten ihr Ziel. 14 von 12.937 Bildabständen dauerten länger als eine Dreißigstelsekunde. Das Maximum während eines Übergangs lag bei 33,45 ms bei der Rückkehr zur Stadt um 08:50 Uhr im Zeitraffer. In M2 waren 31 von 12.670 Bildabständen länger als eine Dreißigstelsekunde. Die Auslastung des Rechners war in beiden Versuchen unkontrolliert. Aus den Einzelmessungen lässt sich weder ein Geschwindigkeitsgewinn noch die Leistung einer größeren Stadt ableiten.

## Sichtprüfung und offener Spieltest

Nach der Zeitmessung haben wir zusätzlich einen Fahrerwechsel auf der oberen Straße geprüft. Beim Wechsel von drei auf zwei Insassen behält der Wagen seine Lackierung und Dachform. Die frühere Aufnahme der Sitzbelegung bleibt erhalten. Der Tagestest prüft außerdem, dass mit Startwert 42 auch im regulären Spiel weitere Fälle auftreten und die Figur mit Tasche im Büro rot wird. Im geprüften Standardlauf geschah das um 10:18 Uhr.

Die Bilder stammen aus dem deutschsprachigen Spiel mit 1.280 × 720 und 1.920 × 1.080. Für die feste Fahrt wurden Haltestelle, Tisch, Bus und Büro aufgenommen. Weitere Aufnahmen zeigen mittags, abends und am Tagesende den regulären Stadtverlauf. Die Ortszahl und die Stadtzahl bleiben in den Detailansichten gleichzeitig lesbar. Die gelbe Tasche behält beim Wechsel zu Rot ihre Farbe.

Noch offen ist die [Beobachtung ohne Einweisung](../superpowers/plans/2026-12-18-erster-fall.md#spieltest-vor-m4). Eine Testperson soll die Tasche wiederfinden, beide Krankenzahlen erklären und schildern, warum die Figur erst im Büro rot wird. Das dient als Ausgangspunkt für den Rückblick in M4.
